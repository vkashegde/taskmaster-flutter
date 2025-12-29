import 'package:flutter/material.dart';

import '../../constants/colors.dart';
import '../../constants/strings.dart';
import '../../constants/size_constants.dart';
import '../../models/task.dart';

class TaskTile extends StatelessWidget {
  const TaskTile({
    super.key,
    required this.task,
    required this.onToggleDone,
    required this.onDelete,
    required this.onEdit,
  });

  final Task task;
  final VoidCallback onToggleDone;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDone = task.isDone;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        color: theme.cardColor.withOpacity(0.9),
        border: Border.all(color: isDone ? kNeonGreen : kNeonCyan, width: 1.2),
        boxShadow: const [
          BoxShadow(color: kNeonCyanShadow, blurRadius: 18, spreadRadius: -4, offset: Offset(0, 8)),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSizes.taskTilePaddingH,
          vertical: AppSizes.taskTilePaddingV,
        ),
        leading: InkWell(
          onTap: onToggleDone,
          borderRadius: BorderRadius.circular(AppSizes.tabBorderRadius),
          child: Container(
            width: AppSizes.taskLeadingSize,
            height: AppSizes.taskLeadingSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isDone ? kNeonGreen : kNeonCyan,
                width: AppSizes.taskLeadingBorderWidth,
              ),
              gradient: isDone ? const LinearGradient(colors: [kNeonGreen, kNeonCyan]) : null,
            ),
            child: isDone ? const Icon(Icons.check, size: 18, color: Colors.black) : null,
          ),
        ),
        title: Text(
          task.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleMedium?.copyWith(
            decoration: isDone ? TextDecoration.lineThrough : null,
            color: isDone ? Colors.white70 : Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (task.description != null && task.description!.isNotEmpty) ...[
              const SizedBox(height: AppSizes.spacingXs),
              Text(
                task.description!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(color: Colors.white70),
              ),
            ],
            const SizedBox(height: AppSizes.spacingSm),
            Row(
              children: [
                Icon(
                  isDone ? Icons.check_circle : Icons.bolt,
                  size: AppSizes.taskStatusIconSize,
                  color: isDone ? kNeonGreen : kNeonYellow,
                ),
                const SizedBox(width: AppSizes.spacingSm),
                Text(
                  isDone ? kLabelCompleted : kLabelNew,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: Colors.white60,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Edit task',
              icon: const Icon(Icons.edit_rounded, size: AppSizes.taskActionIconSize),
              onPressed: onEdit,
            ),
            IconButton(
              tooltip: 'Delete',
              icon: const Icon(Icons.delete_outline_rounded, size: AppSizes.taskActionIconSize),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
