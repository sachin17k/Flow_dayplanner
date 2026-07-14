class Reminder {
  final String id;
  String title;
  String dateTime; // YYYY-MM-DDTHH:MM
  bool completed;
  bool triggered;

  Reminder({
    required this.id,
    required this.title,
    required this.dateTime,
    this.completed = false,
    this.triggered = false,
  });

  factory Reminder.fromJson(Map<String, dynamic> json) {
    return Reminder(
      id: json['id'] as String,
      title: json['title'] as String,
      dateTime: json['dateTime'] as String,
      completed: json['completed'] as bool? ?? false,
      triggered: json['triggered'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'dateTime': dateTime,
      'completed': completed,
      'triggered': triggered,
    };
  }

  Reminder clone() {
    return Reminder(
      id: id,
      title: title,
      dateTime: dateTime,
      completed: completed,
      triggered: triggered,
    );
  }
}
