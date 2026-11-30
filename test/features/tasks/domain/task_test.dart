import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/features/tasks/domain/task.dart';

import '../../../helpers/test_data.dart';

void main() {
  group('Task.copyWith', () {
    test('keeps the due date unless told to clear it', () {
      final original = task('t1', dueDate: day(3));

      expect(original.copyWith(title: 'New').dueDate, day(3));
      expect(original.copyWith(clearDueDate: true).dueDate, isNull);
      expect(original.copyWith(dueDate: day(5)).dueDate, day(5));
    });

    test('never changes id, project or creation time', () {
      final original = task('t1', projectId: 'p9', createdOffset: -2);
      final copy = original.copyWith(
        title: 'Other',
        status: TaskStatus.done,
        priority: TaskPriority.urgent,
      );

      expect(copy.id, 't1');
      expect(copy.projectId, 'p9');
      expect(copy.createdAt, day(-2));
      expect(copy.status, TaskStatus.done);
      expect(copy.priority, TaskPriority.urgent);
    });
  });

  group('Task.isOverdue', () {
    test('is true only for open tasks due before today', () {
      expect(task('a', dueDate: day(-1)).isOverdue(fixedNow), isTrue);
      expect(task('b', dueDate: day(0)).isOverdue(fixedNow), isFalse);
      expect(task('c', dueDate: day(1)).isOverdue(fixedNow), isFalse);
      expect(task('d').isOverdue(fixedNow), isFalse);
      expect(
        task('e', dueDate: day(-1), status: TaskStatus.done)
            .isOverdue(fixedNow),
        isFalse,
      );
    });
  });

  group('compareTasks', () {
    test('sorts open first, then due date, then priority, then age', () {
      final tasks = [
        task('done', status: TaskStatus.done, dueDate: day(-5)),
        task('no-due'),
        task('later', dueDate: day(4)),
        task('soon-low', dueDate: day(1), priority: TaskPriority.low),
        task('soon-high', dueDate: day(1), priority: TaskPriority.high),
        task('no-due-older', createdOffset: -3),
      ]..sort(compareTasks);

      expect(tasks.map((t) => t.id), [
        'soon-high',
        'soon-low',
        'later',
        'no-due-older',
        'no-due',
        'done',
      ]);
    });
  });
}
