enum TaskCategory { personal, financeAdmin, errands, other }

extension TaskCategoryX on TaskCategory {
  String get label {
    switch (this) {
      case TaskCategory.personal:
        return 'Personal';
      case TaskCategory.financeAdmin:
        return 'Finance/Admin';
      case TaskCategory.errands:
        return 'Errands';
      case TaskCategory.other:
        return 'Other';
    }
  }
}

class Task {
  Task({
    required this.id,
    required this.title,
    required this.createdAt,
    this.dueDate,
    this.category = TaskCategory.other,
  });

  final String id;
  String title;
  DateTime createdAt;
  DateTime? dueDate;
  TaskCategory category;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'createdAt': createdAt.toIso8601String(),
        'dueDate': dueDate?.toIso8601String(),
        'category': category.name,
      };

  static Task fromJson(Map<String, dynamic> json) => Task(
        id: json['id'] as String,
        title: json['title'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        dueDate: json['dueDate'] == null
            ? null
            : DateTime.parse(json['dueDate'] as String),
        category: TaskCategory.values.firstWhere(
          (e) => e.name == json['category'],
          orElse: () => TaskCategory.other,
        ),
      );
}
