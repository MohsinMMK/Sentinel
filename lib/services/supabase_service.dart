import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  final SupabaseClient _client = Supabase.instance.client;
  final List<RealtimeChannel> _channels = [];

  SupabaseClient get client => _client;

  // Authentication
  User? get currentUser => _client.auth.currentUser;

  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  Future<AuthResponse> signInWithEmailPassword(String email, String password) async => _client.auth.signInWithPassword(
      email: email,
      password: password,
    );

  Future<AuthResponse> signUpWithEmailPassword(String email, String password, String name, String role) async {
    final response = await _client.auth.signUp(
      email: email,
      password: password,
      data: {
        'name': name,
        'role': role,
      },
    );
    if (response.user != null) {
      await _client.from('profiles').insert({
        'id': response.user!.id,
        'name': name,
        'role': role,
        'status': 'Off Duty',
      });
    }
    return response;
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  // Database Queries
  SupabaseQueryBuilder get profiles => _client.from('profiles');
  SupabaseQueryBuilder get shifts => _client.from('shifts');
  SupabaseQueryBuilder get conciergeLogs => _client.from('concierge_logs');
  SupabaseQueryBuilder get swapRequests => _client.from('swap_requests');
  SupabaseQueryBuilder get buildingSystems => _client.from('building_systems');
  SupabaseQueryBuilder get safetyProtocols => _client.from('safety_protocols');
  SupabaseQueryBuilder get cameraFeeds => _client.from('camera_feeds');
  SupabaseQueryBuilder get notifications => _client.from('notifications');
  SupabaseQueryBuilder get auditLog => _client.from('audit_log');

  // Realtime — stores channel refs for cleanup
  RealtimeChannel subscribeToTable(String table, void Function(PostgresChangePayload) callback) {
    final channel = _client
        .channel('public:$table')
        .onPostgresChanges(event: PostgresChangeEvent.all, schema: 'public', table: table, callback: callback)
        .subscribe();
    _channels.add(channel);
    return channel;
  }

  /// Unsubscribe all realtime channels.
  Future<void> dispose() async {
    for (final channel in _channels) {
      await _client.removeChannel(channel);
    }
    _channels.clear();
  }
}
