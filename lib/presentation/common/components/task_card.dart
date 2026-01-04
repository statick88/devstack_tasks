// lib/presentation/common/components/task_card.dart
import 'package:flutter/material.dart';

import 'package:devstack_tasks/domain/entities/task.dart';
import 'package:devstack_tasks/presentation/common/theme/app_colors.dart';

extension TaskPriorityColorExtension on TaskPriority {
  Color get color {
    switch (this) {
      case TaskPriority.low:
        return AppColors.priorityLow;
      case TaskPriority.medium:
        return AppColors.priorityMedium;
      case TaskPriority.high:
        return AppColors.priorityHigh;
      case TaskPriority.critical:
        return AppColors.priorityCritical;
    }
  }
}

extension TaskStatusColorExtension on TaskStatus {
  Color get color {
    switch (this) {
      case TaskStatus.todo:
        return AppColors.taskTodo;
      case TaskStatus.inProgress:
        return AppColors.taskInProgress;
      case TaskStatus.review:
        return AppColors.taskReview;
      case TaskStatus.done:
        return AppColors.taskDone;
    }
  }
}

class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const TaskCard({
    super.key,
    required this.task,
    required this.onTap,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final priorityColor = task.priority.color;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: task.isTechnicalDebt
                ? AppColors.accent.withOpacity(0.5)
                : theme.colorScheme.outline,
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: priorityColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    task.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurface,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (task.isTechnicalDebt)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'TD',
                      style: TextStyle(
                        color: AppColors.onAccent,
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                    ),
                  ),
              ],
            ),
            if (task.description != null && task.description!.isNotEmpty)
              const SizedBox(height: 8),
            Text(
              task.description!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                if (task.storyPoints > 0)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${task.storyPoints} pts',
                      style: TextStyle(
                        color: theme.colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                    ),
                  ),
                const SizedBox(width: 8),
                if (task.assigneeId.isNotEmpty)
                  Row(
                    children: [
                      Icon(
                        Icons.person_outline,
                        size: 14,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        task.assigneeId,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                const Spacer(),
                if (task.dueDate != null)
                  Row(
                    children: [
                      Icon(
                        Icons.event,
                        size: 14,
                        color: _getDueDateColor(theme),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${task.dueDate!.day}/${task.dueDate!.month}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: _getDueDateColor(theme),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getDueDateColor(ThemeData theme) {
    final now = DateTime.now();
    final dueDate = task.dueDate;
    if (dueDate == null) return theme.colorScheme.onSurfaceVariant;

    final daysLeft = dueDate.difference(now).inDays;
    if (daysLeft < 0) return AppColors.error;
    if (daysLeft <= 2) return AppColors.warning;
    return theme.colorScheme.onSurfaceVariant;
  }
}
