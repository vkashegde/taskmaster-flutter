import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../constants/colors.dart';
import '../constants/strings.dart';
import '../constants/size_constants.dart';
import '../cubit/task_cubit.dart';
import '../models/task.dart';
import 'widgets/task_tile.dart';
import 'widgets/empty_state.dart';
import 'insights/insights_tab.dart';

class TaskHomePage extends StatelessWidget {
  const TaskHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        extendBodyBehindAppBar: false,
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(AppSizes.appBarHeight),
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [kAppBarGradientStart, kAppBarGradientMiddle, kAppBarGradientEnd],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: kNeonCyanGlow,
                  blurRadius: 24,
                  spreadRadius: -8,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: SafeArea(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    kAppTitle,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                      color: Colors.white,
                      shadows: const [
                        Shadow(color: kNeonCyan, offset: Offset(0, 0), blurRadius: 16),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSizes.appBarTitleSpacing),
                  Container(
                    height: AppSizes.tabHeight,
                    margin: const EdgeInsets.symmetric(horizontal: AppSizes.screenPaddingH),
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppSizes.tabBorderRadius),
                      border: Border.all(color: kNeonCyan, width: AppSizes.tabBorderWidth),
                      boxShadow: const [
                        BoxShadow(color: kNeonCyanShadow, blurRadius: 24, spreadRadius: 1),
                      ],
                    ),
                    child: TabBar(
                      indicator: const BoxDecoration(
                        borderRadius: BorderRadius.all(Radius.circular(999)),
                        gradient: LinearGradient(colors: [kNeonCyan, kNeonViolet]),
                      ),
                      indicatorSize: TabBarIndicatorSize.tab,
                      dividerColor: Colors.transparent,
                      labelColor: Colors.black,
                      unselectedLabelColor: Colors.white70,
                      labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                      overlayColor: WidgetStatePropertyAll(Colors.transparent),
                      tabs: const [
                        Tab(text: kTabNew),
                        Tab(text: kTabDone),
                        Tab(text: kTabInsights),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        body: const Padding(
          padding: EdgeInsets.fromLTRB(
            AppSizes.screenPaddingH,
            AppSizes.screenPaddingTop,
            AppSizes.screenPaddingH,
            AppSizes.screenPaddingH,
          ),
          child: TabBarView(children: [_NewTasksTab(), _DoneTasksTab(), InsightsTab()]),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => _showTaskEditor(context),
          child: const Icon(Icons.add_rounded, size: 30),
        ),
      ),
    );
  }
}

class _NewTasksTab extends StatelessWidget {
  const _NewTasksTab();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TaskCubit, TaskState>(
      builder: (context, state) {
        final cubit = context.read<TaskCubit>();
        final tasks = cubit.newTasks;

        if (tasks.isEmpty) {
          return const EmptyState(
            title: kEmptyNewTitle,
            subtitle: kEmptyNewSubtitle,
            icon: Icons.auto_awesome,
          );
        }

        return ListView.separated(
          itemCount: tasks.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final task = tasks[index];
            return TaskTile(
              task: task,
              onToggleDone: () => cubit.toggleDone(task.id),
              onDelete: () => cubit.deleteTask(task.id),
              onEdit: () => _showTaskEditor(context, existing: task),
            );
          },
        );
      },
    );
  }
}

class _DoneTasksTab extends StatelessWidget {
  const _DoneTasksTab();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TaskCubit, TaskState>(
      builder: (context, state) {
        final cubit = context.read<TaskCubit>();
        final tasks = cubit.doneTasks;

        if (tasks.isEmpty) {
          return const EmptyState(
            title: kEmptyDoneTitle,
            subtitle: kEmptyDoneSubtitle,
            icon: Icons.task_alt_rounded,
          );
        }

        return ListView.separated(
          itemCount: tasks.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final task = tasks[index];
            return Opacity(
              opacity: 0.85,
              child: TaskTile(
                task: task,
                onToggleDone: () => cubit.toggleDone(task.id),
                onDelete: () => cubit.deleteTask(task.id),
                onEdit: () => _showTaskEditor(context, existing: task),
              ),
            );
          },
        );
      },
    );
  }
}

void _showTaskEditor(BuildContext context, {Task? existing}) {
  final titleController = TextEditingController(text: existing?.title ?? '');
  final descriptionController = TextEditingController(text: existing?.description ?? '');

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: kGradientDeep,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) {
      final theme = Theme.of(context);
      final isEditing = existing != null;

      return Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  color: Colors.white24,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              isEditing ? kEditorEditTaskTitle : kEditorNewTaskTitle,
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: titleController,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: kEditorTitleLabel,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descriptionController,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: kEditorDescriptionLabel,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text(kEditorCancel),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      final title = titleController.text.trim();
                      final description = descriptionController.text.trim();

                      if (title.isEmpty) {
                        return;
                      }

                      final cubit = context.read<TaskCubit>();

                      if (isEditing) {
                        cubit.updateTask(existing.id, title: title, description: description);
                      } else {
                        cubit.addTask(title, description: description.isEmpty ? null : description);
                      }

                      Navigator.of(context).pop();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kNeonCyan,
                      foregroundColor: Colors.black,
                    ),
                    child: Text(isEditing ? kEditorSave : kEditorAdd),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
}
