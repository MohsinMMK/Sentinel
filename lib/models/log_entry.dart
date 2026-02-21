enum LogEntryType {
  visitor,
  package,
  incident,
  request,
  maintenance,
}

enum LogEntryStatus {
  pending,
  completed,
  active,
}

class LogEntry {
  final String id;
  final LogEntryType type;
  final String title;
  final String subtitle;
  final String time;
  final String date;
  final LogEntryStatus status;

  LogEntry({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.time,
    required this.date,
    this.status = LogEntryStatus.pending,
  });

  LogEntry copyWith({
    String? id,
    LogEntryType? type,
    String? title,
    String? subtitle,
    String? time,
    String? date,
    LogEntryStatus? status,
  }) {
    return LogEntry(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      time: time ?? this.time,
      date: date ?? this.date,
      status: status ?? this.status,
    );
  }
}

extension LogEntryTypeExtension on LogEntryType {
  String get displayName {
    switch (this) {
      case LogEntryType.visitor:
        return 'visitor';
      case LogEntryType.package:
        return 'package';
      case LogEntryType.incident:
        return 'incident';
      case LogEntryType.request:
        return 'request';
      case LogEntryType.maintenance:
        return 'maintenance';
    }
  }

  static LogEntryType fromString(String value) {
    return LogEntryType.values.firstWhere(
      (e) => e.displayName == value.toLowerCase(),
      orElse: () => LogEntryType.visitor,
    );
  }
}

extension LogEntryStatusExtension on LogEntryStatus {
  String get displayName {
    switch (this) {
      case LogEntryStatus.pending:
        return 'pending';
      case LogEntryStatus.completed:
        return 'completed';
      case LogEntryStatus.active:
        return 'active';
    }
  }
}
