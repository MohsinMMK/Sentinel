final class ShiftTask {

  ShiftTask({
    required this.id,
    required this.desc,
    this.completed = false,
  });
  final String id;
  final String desc;
  final bool completed;

  ShiftTask copyWith({
    String? id,
    String? desc,
    bool? completed,
  }) => ShiftTask(
      id: id ?? this.id,
      desc: desc ?? this.desc,
      completed: completed ?? this.completed,
    );
}

final class Shift {

  Shift({
    required this.id,
    required this.day,
    required this.date,
    required this.fullDate,
    required this.time,
    required this.role,
    required this.location,
    this.isToday = false,
    this.color,
    this.tasks,
    this.notes,
  });
  final String id;
  final String day;
  final String date;
  final String fullDate;
  final String time;
  final String role;
  final String location;
  final bool isToday;
  final String? color;
  final List<ShiftTask>? tasks;
  final String? notes;

  Shift copyWith({
    String? id,
    String? day,
    String? date,
    String? fullDate,
    String? time,
    String? role,
    String? location,
    bool? isToday,
    String? color,
    List<ShiftTask>? tasks,
    String? notes,
  }) => Shift(
      id: id ?? this.id,
      day: day ?? this.day,
      date: date ?? this.date,
      fullDate: fullDate ?? this.fullDate,
      time: time ?? this.time,
      role: role ?? this.role,
      location: location ?? this.location,
      isToday: isToday ?? this.isToday,
      color: color ?? this.color,
      tasks: tasks ?? this.tasks,
      notes: notes ?? this.notes,
    );
}

final class WeekDay {

  WeekDay({
    required this.fullDate,
    required this.dayName,
    required this.dayNum,
    this.isToday = false,
    this.hasShift = false,
  });
  final String fullDate;
  final String dayName;
  final String dayNum;
  final bool isToday;
  final bool hasShift;

  WeekDay copyWith({
    String? fullDate,
    String? dayName,
    String? dayNum,
    bool? isToday,
    bool? hasShift,
  }) => WeekDay(
      fullDate: fullDate ?? this.fullDate,
      dayName: dayName ?? this.dayName,
      dayNum: dayNum ?? this.dayNum,
      isToday: isToday ?? this.isToday,
      hasShift: hasShift ?? this.hasShift,
    );
}
