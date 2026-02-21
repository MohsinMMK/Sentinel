import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  final SupabaseClient _client = Supabase.instance.client;

  SupabaseClient get client => _client;

  // Authentication
  User? get currentUser => _client.auth.currentUser;
  
  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  Future<AuthResponse> signInWithEmailPassword(String email, String password) async {
    return await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<AuthResponse> signUpWithEmailPassword(String email, String password, String name, String role) async {
    final response = await _client.auth.signUp(
      email: email,
      password: password,
      data: {
        'name': name,
        'role': role,
      },
    );
    // Profile is created via RLS/triggers or manually after signup depending on setup.
    // Assuming we insert profile manually for now.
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

  // Realtime
  RealtimeChannel subscribeToTable(String table, void Function(PostgresChangePayload) callback) {
    return _client
        .channel('public:$table')
        .onPostgresChanges(event: PostgresChangeEvent.all, schema: 'public', table: table, callback: callback)
        .subscribe();
  }
}
