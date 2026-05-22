import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../state/app_state.dart';

class TasksScreen extends StatelessWidget {
  const TasksScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    if (state.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Accepted Tasks', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          if (state.tasks.isEmpty)
            const Text('No tasks yet. Accept suggestions from the Inbox.')
          else
            ...state.tasks.map(
              (task) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  title: Text(task.title),
                  subtitle: Text('${task.category.label} • ${task.dueDate == null ? 'No due date' : DateFormat.yMMMd().format(task.dueDate!)}'),
                ),
              ),
            )
        ],
      ),
    );
  }
}
