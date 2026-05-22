import 'task.dart';

class SuggestedTask {
  SuggestedTask({
    required this.title,
    required this.category,
    this.dueDate,
    this.needsConfirmation = false,
  });

  String title;
  TaskCategory category;
  DateTime? dueDate;
  bool needsConfirmation;
}
