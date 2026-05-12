final class AuditEntry {

  AuditEntry({
    required this.id,
    required this.actorName,
    required this.action,
    this.targetType,
    this.metadata = const {},
    required this.createdAt,
  });
  final String id;
  final String actorName;
  final String action;
  final String? targetType;
  final Map<String, dynamic> metadata;
  final DateTime createdAt;

  String get actionDescription => switch (action) {
      'role_change' => () {
        final oldRole = metadata['old_role'] ?? '?';
        final newRole = metadata['new_role'] ?? '?';
        final userName = metadata['user_name'] ?? 'User';
        return "Changed $userName's role from $oldRole to $newRole";
      }(),
      'sos_trigger' => 'Triggered Emergency SOS',
      'sos_resolve' => 'Resolved Emergency SOS',
      'shift_create' => 'Created shift: ${metadata['role'] ?? 'Shift'}',
      'shift_delete' => 'Deleted shift: ${metadata['role'] ?? 'Shift'}',
      'swap_approve' => 'Approved a swap request',
      'swap_decline' => 'Declined a swap request',
      'log_create' => 'Created a log entry',
      _ => action,
    };
}
