/// One task in Habitly.
class Task {
  final String title;
  final String description;
  final String timeToComplete;
  final String reminder;
  final DateTime due;
  final String priority; // 'Low', 'Medium' or 'High'
  final List<String> tags;
  final bool done;

  const Task({
    required this.title,
    required this.due,
    this.description = '',
    this.timeToComplete = '30 min',
    this.reminder = '1 hour before',
    this.priority = 'Medium',
    this.tags = const [],
    this.done = false,
  });

  /// A copy of this task with "done" switched on or off.
  Task copyWith({bool? done}) {
    return Task(
      title: title,
      due: due,
      description: description,
      timeToComplete: timeToComplete,
      reminder: reminder,
      priority: priority,
      tags: tags,
      done: done ?? this.done,
    );
  }

  /// Turns the task into data that can be saved (LOCAL STORAGE).
  Map<String, dynamic> toJson() => {
    'title': title,
    'description': description,
    'timeToComplete': timeToComplete,
    'reminder': reminder,
    'due': due.toIso8601String(),
    'priority': priority,
    'tags': tags,
    'done': done,
  };

  /// Builds a task back from saved data.
  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      timeToComplete: json['timeToComplete'] as String? ?? '30 min',
      reminder: json['reminder'] as String? ?? '1 hour before',
      due: DateTime.parse(json['due'] as String),
      priority: json['priority'] as String? ?? 'Medium',
      tags: List<String>.from(json['tags'] as List? ?? const []),
      done: json['done'] as bool? ?? false,
    );
  }

  /// Days until due: 0 = today, 1 = tomorrow, negative = overdue.
  int get daysLeft {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return DateTime(due.year, due.month, due.day).difference(today).inDays;
  }

  String get dueLabel => dueLabelFor(due);
}

/// "Today", "Tomorrow", "In 3 days" or "Overdue".
String dueLabelFor(DateTime due) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final days = DateTime(due.year, due.month, due.day).difference(today).inDays;
  if (days < 0) return 'Overdue';
  if (days == 0) return 'Today';
  if (days == 1) return 'Tomorrow';
  return 'In $days days';
}

/// The tags used everywhere in the app.
const taskTags = ['Home', 'Work', 'Travel', 'Personal', 'Admin', 'Hobby'];
