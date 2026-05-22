import 'package:flutter_test/flutter_test.dart';
import 'package:life_inbox/src/services/task_extractor.dart';

void main() {
  final extractor = TaskExtractor();

  test('splits multi-intent transcript into multiple suggestions', () {
    final result = extractor.extract(
      'Need to renew car rego next week and pick up dry cleaning before friday',
      now: DateTime(2026, 5, 22),
    );

    expect(result.suggestions.length, 2);
    expect(result.suggestions.first.title.toLowerCase(), contains('renew car rego'));
    expect(result.suggestions.last.title.toLowerCase(), contains('pick up dry cleaning'));
  });

  test('infers tomorrow date', () {
    final result = extractor.extract('Call council tomorrow', now: DateTime(2026, 5, 22));
    expect(result.suggestions.first.dueDate, DateTime(2026, 5, 23));
  });

  test('categorizes finance/admin from rego keyword', () {
    final result = extractor.extract('Renew rego next week', now: DateTime(2026, 5, 22));
    expect(result.suggestions.first.category.name, 'financeAdmin');
  });
}
