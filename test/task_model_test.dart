import 'package:flutter_test/flutter_test.dart';
import 'package:life_inbox/src/models/task.dart';

void main() {
  test('task category labels are stable', () {
    expect(TaskCategory.personal.label, 'Personal');
    expect(TaskCategory.financeAdmin.label, 'Finance/Admin');
    expect(TaskCategory.errands.label, 'Errands');
    expect(TaskCategory.other.label, 'Other');
  });
}
