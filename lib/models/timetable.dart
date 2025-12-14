class TimetableEntry {
  final String timeRange; // e.g., "09:00 AM - 10:00 AM"
  final String subject;
  final String roomNumber;
  final String teacherId;

  TimetableEntry({
    required this.timeRange,
    required this.subject,
    required this.roomNumber,
    required this.teacherId,
  });

  Map<String, dynamic> toJson() {
    return {
      'timeRange': timeRange,
      'subject': subject,
      'roomNumber': roomNumber,
      'teacherId': teacherId,
    };
  }

  factory TimetableEntry.fromJson(Map<String, dynamic> json) {
    return TimetableEntry(
      timeRange: json['timeRange'] as String,
      subject: json['subject'] as String,
      roomNumber: json['roomNumber'] as String,
      teacherId: json['teacherId'] as String,
    );
  }

  TimetableEntry copyWith({
    String? timeRange,
    String? subject,
    String? roomNumber,
    String? teacherId,
  }) {
    return TimetableEntry(
      timeRange: timeRange ?? this.timeRange,
      subject: subject ?? this.subject,
      roomNumber: roomNumber ?? this.roomNumber,
      teacherId: teacherId ?? this.teacherId,
    );
  }
}

enum WeekDay {
  monday,
  tuesday,
  wednesday,
  thursday,
  friday,
  saturday,
  sunday;

  String get displayName {
    switch (this) {
      case WeekDay.monday:
        return 'Monday';
      case WeekDay.tuesday:
        return 'Tuesday';
      case WeekDay.wednesday:
        return 'Wednesday';
      case WeekDay.thursday:
        return 'Thursday';
      case WeekDay.friday:
        return 'Friday';
      case WeekDay.saturday:
        return 'Saturday';
      case WeekDay.sunday:
        return 'Sunday';
    }
  }
}

class Timetable {
  final String id;
  final String classId; // Reference to ClassModel id
  final String section; // Section of the class
  final Map<String, List<TimetableEntry>>
  schedule; // Key: weekday, Value: list of entries
  final DateTime createdAt;
  final DateTime updatedAt;

  Timetable({
    required this.id,
    required this.classId,
    required this.section,
    required this.schedule,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'classId': classId,
      'section': section,
      'schedule': schedule.map(
        (key, value) => MapEntry(key, value.map((e) => e.toJson()).toList()),
      ),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Timetable.fromJson(Map<String, dynamic> json) {
    var scheduleMap = json['schedule'] as Map<String, dynamic>;
    Map<String, List<TimetableEntry>> schedule = {};

    scheduleMap.forEach((key, value) {
      if (value is List) {
        schedule[key] = value
            .map(
              (item) => TimetableEntry.fromJson(item as Map<String, dynamic>),
            )
            .toList();
      }
    });

    return Timetable(
      id: json['id'] as String,
      classId: json['classId'] as String,
      section: json['section'] as String,
      schedule: schedule,
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Timetable copyWith({
    String? id,
    String? classId,
    String? section,
    Map<String, List<TimetableEntry>>? schedule,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Timetable(
      id: id ?? this.id,
      classId: classId ?? this.classId,
      section: section ?? this.section,
      schedule: schedule ?? this.schedule,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Get timetable entries for a specific day
  List<TimetableEntry> getEntriesForDay(WeekDay day) {
    return schedule[day.name] ?? [];
  }

  // Add or update an entry for a specific day
  Timetable updateEntryForDay(WeekDay day, TimetableEntry entry) {
    final daySchedule = List<TimetableEntry>.from(schedule[day.name] ?? []);
    daySchedule.add(entry);

    final updatedSchedule = Map<String, List<TimetableEntry>>.from(schedule);
    updatedSchedule[day.name] = daySchedule;

    return copyWith(schedule: updatedSchedule, updatedAt: DateTime.now());
  }
}
