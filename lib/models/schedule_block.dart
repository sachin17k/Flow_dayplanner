class ScheduleBlock {
  final String id;
  String title;
  String startTime; // HH:MM
  String endTime;   // HH:MM
  String repeatType; // 'single' | 'weekdays' | 'custom'
  String date;       // YYYY-MM-DD (for single type)
  List<int> repeatDays; // e.g. [1, 3, 5] for Mon, Wed, Fri (0=Sun, 6=Sat)
  bool completed;     // for single type
  Map<String, Map<String, int>> completedDates; // e.g. {"2026-07-12": {"xpAwarded": 10, "goldAwarded": 5}} (for recurring types)
  int xpAwarded;
  int goldAwarded;

  // Transient properties used in calendar layout positioning math
  int startMin = 0;
  int endMin = 0;
  int colIndex = 0;
  int totalCols = 1;

  ScheduleBlock({
    required this.id,
    required this.title,
    required this.startTime,
    required this.endTime,
    required this.repeatType,
    required this.date,
    required this.repeatDays,
    this.completed = false,
    Map<String, Map<String, int>>? completedDates,
    this.xpAwarded = 0,
    this.goldAwarded = 0,
  }) : completedDates = completedDates ?? {};

  factory ScheduleBlock.fromJson(Map<String, dynamic> json) {
    // Deserialize completedDates map safely
    final completedDatesRaw = json['completedDates'] as Map<String, dynamic>? ?? {};
    final Map<String, Map<String, int>> completedDatesMap = {};
    completedDatesRaw.forEach((dateKey, val) {
      if (val is Map) {
        completedDatesMap[dateKey] = {
          'xpAwarded': (val['xpAwarded'] as num? ?? 10).toInt(),
          'goldAwarded': (val['goldAwarded'] as num? ?? 5).toInt(),
        };
      }
    });

    return ScheduleBlock(
      id: json['id'] as String,
      title: json['title'] as String,
      startTime: json['startTime'] as String,
      endTime: json['endTime'] as String,
      repeatType: json['repeatType'] as String? ?? 'single',
      date: json['date'] as String? ?? '',
      repeatDays: List<int>.from(json['repeatDays'] as List? ?? []),
      completed: json['completed'] as bool? ?? false,
      completedDates: completedDatesMap,
      xpAwarded: json['xpAwarded'] as int? ?? 0,
      goldAwarded: json['goldAwarded'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'startTime': startTime,
      'endTime': endTime,
      'repeatType': repeatType,
      'date': date,
      'repeatDays': repeatDays,
      'completed': completed,
      'completedDates': completedDates,
      'xpAwarded': xpAwarded,
      'goldAwarded': goldAwarded,
    };
  }

  ScheduleBlock clone() {
    return ScheduleBlock(
      id: id,
      title: title,
      startTime: startTime,
      endTime: endTime,
      repeatType: repeatType,
      date: date,
      repeatDays: List<int>.from(repeatDays),
      completed: completed,
      completedDates: Map<String, Map<String, int>>.from(completedDates),
      xpAwarded: xpAwarded,
      goldAwarded: goldAwarded,
    );
  }
}
