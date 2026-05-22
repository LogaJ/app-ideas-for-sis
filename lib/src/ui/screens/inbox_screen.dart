import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/suggested_task.dart';
import '../../models/task.dart';
import '../../state/app_state.dart';

class InboxScreen extends StatelessWidget {
  const InboxScreen({
    super.key,
    required this.state,
    required this.onToggleListening,
  });

  final AppState state;
  final Future<void> Function() onToggleListening;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF6D28D9), Color(0xFF7C3AED)],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Life Inbox', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                const Text('Capture chaos, convert to clear actions', style: TextStyle(color: Colors.white70)),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(12)),
                  child: Text(
                    state.transcript.isEmpty
                        ? '🎙️ Quick Capture: Tap mic and speak your life admin tasks.'
                        : '🎙️ ${state.transcript}',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: onToggleListening,
                        icon: Icon(state.listening ? Icons.stop : Icons.mic),
                        label: Text(state.listening ? 'Stop Listening' : 'Start Voice Capture'),
                      ),
                    ),
                  ],
                ),
                if (state.captureError != null) ...[
                  const SizedBox(height: 8),
                  Text(state.captureError!, style: const TextStyle(color: Color(0xFFFECACA))),
                ]
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text('Inbox Items → Suggested Actions', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                if (state.suggestions.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(border: Border.all(color: Colors.black12), borderRadius: BorderRadius.circular(12)),
                    child: const Text('No suggestions yet. Capture voice input to generate tasks.'),
                  )
                else
                  ...List.generate(
                    state.suggestions.length,
                    (i) => _SuggestionCard(
                      suggestion: state.suggestions[i],
                      onEdit: (updated) => state.updateSuggestion(i, updated),
                    ),
                  ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: state.suggestions.isEmpty ? null : state.acceptAllSuggestions,
                  icon: const Icon(Icons.done_all),
                  label: const Text('Accept All Suggestions'),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}

class _SuggestionCard extends StatelessWidget {
  const _SuggestionCard({required this.suggestion, required this.onEdit});

  final SuggestedTask suggestion;
  final ValueChanged<SuggestedTask> onEdit;

  @override
  Widget build(BuildContext context) {
    final due = suggestion.dueDate == null ? 'No due date inferred' : DateFormat.yMMMd().format(suggestion.dueDate!);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(suggestion.title, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              children: [
                Chip(label: Text(suggestion.category.label)),
                Chip(label: Text(due)),
                Chip(
                  label: Text(suggestion.needsConfirmation ? 'Needs confirmation' : 'Ready'),
                  backgroundColor: suggestion.needsConfirmation ? const Color(0xFFFEF3C7) : const Color(0xFFDCFCE7),
                ),
              ],
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () async {
                  final edited = await showDialog<SuggestedTask>(
                    context: context,
                    builder: (_) => _EditSuggestionDialog(original: suggestion),
                  );
                  if (edited != null) onEdit(edited);
                },
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Edit'),
              ),
            )
          ],
        ),
      ),
    );
  }
}

class _EditSuggestionDialog extends StatefulWidget {
  const _EditSuggestionDialog({required this.original});

  final SuggestedTask original;

  @override
  State<_EditSuggestionDialog> createState() => _EditSuggestionDialogState();
}

class _EditSuggestionDialogState extends State<_EditSuggestionDialog> {
  late final TextEditingController _titleController;
  late TaskCategory _category;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.original.title);
    _category = widget.original.category;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Suggested Task'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(controller: _titleController, decoration: const InputDecoration(labelText: 'Title')),
          const SizedBox(height: 12),
          DropdownButtonFormField<TaskCategory>(
            value: _category,
            items: TaskCategory.values
                .map((c) => DropdownMenuItem(value: c, child: Text(c.label)))
                .toList(),
            onChanged: (v) => setState(() => _category = v ?? TaskCategory.other),
            decoration: const InputDecoration(labelText: 'Category'),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: () {
            Navigator.pop(
              context,
              SuggestedTask(
                title: _titleController.text.trim(),
                category: _category,
                dueDate: widget.original.dueDate,
                needsConfirmation: false,
              ),
            );
          },
          child: const Text('Save'),
        )
      ],
    );
  }
}
