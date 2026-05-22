import 'package:intl/intl.dart';

import '../models/suggested_task.dart';
import '../models/task.dart';

class ExtractionResult {
  ExtractionResult({required this.rawText, required this.suggestions});

  final String rawText;
  final List<SuggestedTask> suggestions;
}

class TaskExtractor {
  ExtractionResult extract(String text, {DateTime? now}) {
    final sourceNow = now ?? DateTime.now();
    final cleaned = text.trim();
    if (cleaned.isEmpty) {
      return ExtractionResult(rawText: cleaned, suggestions: []);
    }

    final parts = _splitIntoCandidatePhrases(cleaned);
    final suggestions = <SuggestedTask>[];

    for (final p in parts) {
      final title = _normalizeTitle(p);
      if (title.isEmpty) continue;
      final dueDate = _inferDueDate(p, sourceNow);
      final category = _inferCategory(p);
      final needsConfirmation = dueDate == null || title.split(' ').length < 2;

      suggestions.add(SuggestedTask(
        title: title,
        category: category,
        dueDate: dueDate,
        needsConfirmation: needsConfirmation,
      ));
    }

    return ExtractionResult(rawText: cleaned, suggestions: suggestions);
  }

  List<String> _splitIntoCandidatePhrases(String text) {
    final normalized = text
        .replaceAll(RegExp(r'\band\b', caseSensitive: false), ',')
        .replaceAll(RegExp(r'\bthen\b', caseSensitive: false), ',');
    return normalized
        .split(RegExp(r'[\n,;]'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  String _normalizeTitle(String raw) {
    var t = raw.trim();
    t = t.replaceAll(RegExp(r'^(need to|remember to|please|must)\s+', caseSensitive: false), '');
    t = t.replaceAll(RegExp(r'\b(today|tomorrow|next week|this week|monday|tuesday|wednesday|thursday|friday|saturday|sunday)\b', caseSensitive: false), '').trim();
    t = t.replaceAll(RegExp(r'\s+'), ' ');
    if (t.isEmpty) return '';
    return '${t[0].toUpperCase()}${t.substring(1)}';
  }

  TaskCategory _inferCategory(String text) {
    final t = text.toLowerCase();
    if (RegExp(r'(rego|registration|bill|tax|insurance|council|paperwork|renew)').hasMatch(t)) {
      return TaskCategory.financeAdmin;
    }
    if (RegExp(r'(pickup|pick up|drop off|store|chemist|post office|shopping|buy)').hasMatch(t)) {
      return TaskCategory.errands;
    }
    if (RegExp(r'(birthday|dinner|call|book|gift|family)').hasMatch(t)) {
      return TaskCategory.personal;
    }
    return TaskCategory.other;
  }

  DateTime? _inferDueDate(String text, DateTime now) {
    final t = text.toLowerCase();
    if (t.contains('today')) return DateTime(now.year, now.month, now.day);
    if (t.contains('tomorrow')) {
      final dt = now.add(const Duration(days: 1));
      return DateTime(dt.year, dt.month, dt.day);
    }
    if (t.contains('next week')) {
      final dt = now.add(const Duration(days: 7));
      return DateTime(dt.year, dt.month, dt.day);
    }
    if (t.contains('this week')) {
      final dt = now.add(Duration(days: (7 - now.weekday).clamp(0, 6)));
      return DateTime(dt.year, dt.month, dt.day);
    }

    const weekdays = {
      'monday': DateTime.monday,
      'tuesday': DateTime.tuesday,
      'wednesday': DateTime.wednesday,
      'thursday': DateTime.thursday,
      'friday': DateTime.friday,
      'saturday': DateTime.saturday,
      'sunday': DateTime.sunday,
    };

    for (final entry in weekdays.entries) {
      if (t.contains(entry.key)) {
        final delta = (entry.value - now.weekday + 7) % 7;
        final days = delta == 0 ? 7 : delta;
        final dt = now.add(Duration(days: days));
        return DateTime(dt.year, dt.month, dt.day);
      }
    }

    final byDatePattern = RegExp(r'\bby\s+(\d{1,2}/\d{1,2})\b');
    final match = byDatePattern.firstMatch(t);
    if (match != null) {
      final value = match.group(1)!;
      final parsed = DateFormat('d/M').parseStrict(value);
      final candidate = DateTime(now.year, parsed.month, parsed.day);
      if (candidate.isBefore(now)) {
        return DateTime(now.year + 1, parsed.month, parsed.day);
      }
      return candidate;
    }
    return null;
  }
}
