class Task {
  final String id;
  String title;
  String priority; // 'low' | 'medium' | 'high'
  bool completed;
  bool repeatDaily;
  String createdDate;
  String? completedDate;
  int xpAwarded;
  int goldAwarded;

  Task({
    required this.id,
    required this.title,
    required this.priority,
    this.completed = false,
    this.repeatDaily = false,
    required this.createdDate,
    this.completedDate,
    this.xpAwarded = 0,
    this.goldAwarded = 0,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] as String,
      title: json['title'] as String,
      priority: json['priority'] as String,
      completed: json['completed'] as bool? ?? false,
      repeatDaily: json['repeatDaily'] as bool? ?? false,
      createdDate: json['createdDate'] as String,
      completedDate: json['completedDate'] as String?,
      xpAwarded: json['xpAwarded'] as int? ?? 0,
      goldAwarded: json['goldAwarded'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'priority': priority,
      'completed': completed,
      'repeatDaily': repeatDaily,
      'createdDate': createdDate,
      'completedDate': completedDate,
      'xpAwarded': xpAwarded,
      'goldAwarded': goldAwarded,
    };
  }

  Task clone() {
    return Task(
      id: id,
      title: title,
      priority: priority,
      completed: completed,
      repeatDaily: repeatDaily,
      createdDate: createdDate,
      completedDate: completedDate,
      xpAwarded: xpAwarded,
      goldAwarded: goldAwarded,
    );
  }
}
