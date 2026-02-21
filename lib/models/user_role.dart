enum Permission {
  createLogs,
  manageTasks,
  requestSwaps,
  approveSwaps,
  resolveIssues,
  triggerSos,
  createShifts,
  manageUsers,
  viewAuditLog,
  viewReports,
}

enum UserRole {
  guard,
  concierge,
  lead,
  admin;

  int get level => switch (this) {
    UserRole.guard => 0,
    UserRole.concierge => 1,
    UserRole.lead => 2,
    UserRole.admin => 3,
  };

  String get displayName => switch (this) {
    UserRole.guard => 'Guard',
    UserRole.concierge => 'Concierge',
    UserRole.lead => 'Lead',
    UserRole.admin => 'Admin',
  };

  bool hasPermission(Permission p) => switch (p) {
    Permission.createLogs => level >= UserRole.concierge.level,
    Permission.manageTasks => level >= UserRole.concierge.level,
    Permission.requestSwaps => level >= UserRole.concierge.level,
    Permission.approveSwaps => level >= UserRole.lead.level,
    Permission.resolveIssues => level >= UserRole.lead.level,
    Permission.triggerSos => level >= UserRole.lead.level,
    Permission.createShifts => level >= UserRole.admin.level,
    Permission.manageUsers => level >= UserRole.admin.level,
    Permission.viewAuditLog => level >= UserRole.lead.level,
    Permission.viewReports => level >= UserRole.lead.level,
  };

  static UserRole fromString(String? value) => switch (value) {
    'Concierge' => UserRole.concierge,
    'Lead' => UserRole.lead,
    'Admin' => UserRole.admin,
    _ => UserRole.guard,
  };
}
