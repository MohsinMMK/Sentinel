import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sentinel/services/supabase_service.dart';

/// Minimal mock of [SupabaseService] for unit/widget tests.
/// All database operations are no-ops or return empty values.
class MockSupabaseService implements SupabaseService {
  @override
  SupabaseClient get client => throw UnimplementedError();

  @override
  User? get currentUser => null;

  @override
  Stream<AuthState> get authStateChanges => const Stream.empty();

  @override
  Future<AuthResponse> signInWithEmailPassword(String email, String password) async {
    return AuthResponse();
  }

  @override
  Future<AuthResponse> signUpWithEmailPassword(String email, String password, String name, String role) async {
    return AuthResponse();
  }

  @override
  Future<void> signOut() async {}

  @override
  SupabaseQueryBuilder get profiles => throw UnimplementedError();

  @override
  SupabaseQueryBuilder get shifts => throw UnimplementedError();

  @override
  SupabaseQueryBuilder get conciergeLogs => throw UnimplementedError();

  @override
  SupabaseQueryBuilder get swapRequests => throw UnimplementedError();

  @override
  SupabaseQueryBuilder get buildingSystems => throw UnimplementedError();

  @override
  SupabaseQueryBuilder get safetyProtocols => throw UnimplementedError();

  @override
  SupabaseQueryBuilder get cameraFeeds => throw UnimplementedError();

  @override
  SupabaseQueryBuilder get notifications => throw UnimplementedError();

  @override
  SupabaseQueryBuilder get auditLog => throw UnimplementedError();

  @override
  RealtimeChannel subscribeToTable(String table, void Function(PostgresChangePayload) callback) {
    return FakeRealtimeChannel();
  }

  @override
  Future<void> dispose() async {}
}

class FakeRealtimeChannel implements RealtimeChannel {
  @override
  String get topic => 'fake';

  @override
  RealtimeChannel on(String type, Function(dynamic) callback) => this;

  @override
  RealtimeChannel subscribe([Function(String, [String?])? callback]) => this;

  @override
  RealtimeChannel unsubscribe([Function(String, [String?])? callback]) => this;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
