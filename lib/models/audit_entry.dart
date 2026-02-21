class AuditEntry {
  final String id;
  final String actorName;
  final String action;
  final String? targetType;
  final Map<String, dynamic> metadata;
  final DateTime createdAt;

  AuditEntry({
    required this.id,
    required this.actorName,
    required this.action,
    this.targetType,
    this.metadata = const {},
    required this.createdAt,
  });

  String get actionDescription {
    switch (action) {
      case 'role_change':
        final oldRole = metadata['old_role'] ?? '?';
        final newRole = metadata['new_role'] ?? '?';
        final userName = metadata['user_name'] ?? 'User';
        return 'Changed $userName\'s role from $oldRole to $newRole';
      case 'sos_trigger':
        return 'Triggered Emergency SOS';
      case 'sos_resolve':
        return 'Resolved Emergency SOS';
      case 'shift_create':
        final role = metadata['role'] ?? 'Shift';
        return 'Created shift: $role';
      case 'shift_delete':
        final role = metadata['role'] ?? 'Shift';
        return 'Deleted shift: $role';
      case 'swap_approve':
        return 'Approved a swap request';
      case 'swap_decline':
        return 'Declined a swap request';
      case 'log_create':
        return 'Created a log entry';
      default:
        return action;
    }
  }
}
