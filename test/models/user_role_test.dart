import 'package:flutter_test/flutter_test.dart';
import 'package:sentinel/models/models.dart';

void main() {
  group('UserRole', () {
    test('levels are correct', () {
      expect(UserRole.guard.level, 0);
      expect(UserRole.concierge.level, 1);
      expect(UserRole.lead.level, 2);
      expect(UserRole.admin.level, 3);
    });

    test('display names are correct', () {
      expect(UserRole.guard.displayName, 'Guard');
      expect(UserRole.concierge.displayName, 'Concierge');
      expect(UserRole.lead.displayName, 'Lead');
      expect(UserRole.admin.displayName, 'Admin');
    });

    test('guard has no permissions', () {
      expect(UserRole.guard.hasPermission(Permission.createLogs), false);
      expect(UserRole.guard.hasPermission(Permission.manageTasks), false);
      expect(UserRole.guard.hasPermission(Permission.requestSwaps), false);
      expect(UserRole.guard.hasPermission(Permission.approveSwaps), false);
      expect(UserRole.guard.hasPermission(Permission.triggerSos), false);
      expect(UserRole.guard.hasPermission(Permission.createShifts), false);
      expect(UserRole.guard.hasPermission(Permission.manageUsers), false);
    });

    test('concierge can create logs, manage tasks, request swaps', () {
      expect(UserRole.concierge.hasPermission(Permission.createLogs), true);
      expect(UserRole.concierge.hasPermission(Permission.manageTasks), true);
      expect(UserRole.concierge.hasPermission(Permission.requestSwaps), true);
      expect(UserRole.concierge.hasPermission(Permission.approveSwaps), false);
      expect(UserRole.concierge.hasPermission(Permission.triggerSos), false);
    });

    test('lead has all concierge + lead permissions', () {
      expect(UserRole.lead.hasPermission(Permission.createLogs), true);
      expect(UserRole.lead.hasPermission(Permission.approveSwaps), true);
      expect(UserRole.lead.hasPermission(Permission.resolveIssues), true);
      expect(UserRole.lead.hasPermission(Permission.triggerSos), true);
      expect(UserRole.lead.hasPermission(Permission.viewAuditLog), true);
      expect(UserRole.lead.hasPermission(Permission.viewReports), true);
      expect(UserRole.lead.hasPermission(Permission.createShifts), false);
      expect(UserRole.lead.hasPermission(Permission.manageUsers), false);
    });

    test('admin has all permissions', () {
      for (final p in Permission.values) {
        expect(UserRole.admin.hasPermission(p), true, reason: 'Admin should have $p');
      }
    });

    test('fromString parses correctly', () {
      expect(UserRole.fromString('Admin'), UserRole.admin);
      expect(UserRole.fromString('Lead'), UserRole.lead);
      expect(UserRole.fromString('Concierge'), UserRole.concierge);
      expect(UserRole.fromString('Guard'), UserRole.guard);
      expect(UserRole.fromString(null), UserRole.guard);
      expect(UserRole.fromString('Unknown'), UserRole.guard);
    });
  });
}
