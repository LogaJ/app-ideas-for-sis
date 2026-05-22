import 'package:flutter/foundation.dart';

import '../models/suggested_task.dart';
import '../models/task.dart';
import '../services/task_extractor.dart';
import '../services/task_repository.dart';

class AppState extends ChangeNotifier {
  AppState({required TaskRepository repository, TaskExtractor? extractor})
      : _repository = repository,
        _extractor = extractor ?? TaskExtractor();

  final TaskRepository _repository;
  final TaskExtractor _extractor;

  bool loading = true;
  bool listening = false;
  String transcript = '';
  String? captureError;
  int selectedTab = 0;

  final List<SuggestedTask> suggestions = [];
  final List<Task> tasks = [];

  Future<void> load() async {
    loading = true;
    notifyListeners();
    tasks
      ..clear()
      ..addAll(await _repository.loadTasks());
    loading = false;
    notifyListeners();
  }

  void setTab(int index) {
    selectedTab = index;
    notifyListeners();
  }

  void setListening(bool value) {
    listening = value;
    notifyListeners();
  }

  void setTranscript(String text) {
    transcript = text;
    notifyListeners();
  }

  void setCaptureError(String? error) {
    captureError = error;
    notifyListeners();
  }

  void processTranscript() {
    final result = _extractor.extract(transcript);
    suggestions
      ..clear()
      ..addAll(result.suggestions);
    notifyListeners();
  }

  void updateSuggestion(int index, SuggestedTask task) {
    suggestions[index] = task;
    notifyListeners();
  }

  Future<void> acceptAllSuggestions() async {
    if (suggestions.isEmpty) return;
    final now = DateTime.now();
    for (final s in suggestions) {
      tasks.insert(
        0,
        Task(
          id: '${now.microsecondsSinceEpoch}-${s.title.hashCode}',
          title: s.title,
          createdAt: now,
          dueDate: s.dueDate,
          category: s.category,
        ),
      );
    }
    suggestions.clear();
    transcript = '';
    await _repository.saveTasks(tasks);
    notifyListeners();
  }
}
