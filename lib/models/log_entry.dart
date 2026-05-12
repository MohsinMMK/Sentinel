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

final class LogEntry {

  LogEntry({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.time,
    required this.date,
    this.status = LogEntryStatus.pending,
  });
  final String id;
  final LogEntryType type;
  final String title;
  final String subtitle;
  final String time;
  final String date;
  final LogEntryStatus status;

  LogEntry copyWith({
    String? id,
    LogEntryType? type,
    String? title,
    String? subtitle,
    String? time,
    String? date,
    LogEntryStatus? status,
  }) => LogEntry(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      time: time ?? this.time,
      date: date ?? this.date,
      status: status ?? this.status,
    );
}

extension LogEntryTypeExtension on LogEntryType {
  String get displayName => switch (this) {
    LogEntryType.visitor => 'visitor',
    LogEntryType.package => 'package',
    LogEntryType.incident => 'incident',
    LogEntryType.request => 'request',
    LogEntryType.maintenance => 'maintenance',
  };

  static LogEntryType fromString(String value) => LogEntryType.values.firstWhere(
      (e) => e.displayName == value.toLowerCase(),
      orElse: () => LogEntryType.visitor,
    );
}

extension LogEntryStatusExtension on LogEntryStatus {
  String get displayName => switch (this) {
    LogEntryStatus.pending => 'pending',
    LogEntryStatus.completed => 'completed',
    LogEntryStatus.active => 'active',
  };
}
