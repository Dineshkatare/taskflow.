import 'package:material_ui/material_ui.dart';

import '../domain/task.dart';

/// Icon and color for each priority, shared by the list and the form.
extension TaskPriorityStyle on TaskPriority {
  IconData get icon => switch (this) {
        TaskPriority.low => Icons.keyboard_arrow_down,
        TaskPriority.medium => Icons.drag_handle,
        TaskPriority.high => Icons.keyboard_arrow_up,
        TaskPriority.urgent => Icons.keyboard_double_arrow_up,
      };

  Color color(ColorScheme scheme) => switch (this) {
        TaskPriority.low => scheme.outline,
        TaskPriority.medium => scheme.primary,
        TaskPriority.high => scheme.tertiary,
        TaskPriority.urgent => scheme.error,
      };
}

/// Icon for each status, shared by the list and the form.
extension TaskStatusStyle on TaskStatus {
  IconData get icon => switch (this) {
        TaskStatus.todo => Icons.radio_button_unchecked,
        TaskStatus.inProgress => Icons.timelapse,
        TaskStatus.done => Icons.check_circle,
      };
}
