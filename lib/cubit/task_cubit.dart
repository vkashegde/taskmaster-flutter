import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:collection/collection.dart';

import '../models/task.dart';

part 'task_state.dart';

class TaskCubit extends HydratedCubit<TaskState> {
  TaskCubit() : super(const TaskState());

  void addTask(String title, {String? description}) {
    if (title.trim().isEmpty) return;
    final task = Task.create(title: title, description: description);
    emit(state.copyWith(tasks: [task, ...state.tasks]));
  }

  void updateTask(String id, {String? title, String? description}) {
    final updated = state.tasks
        .map(
          (t) => t.id == id
              ? t.copyWith(
                  title: title?.trim().isEmpty ?? false ? t.title : title?.trim() ?? t.title,
                  description: description?.trim().isEmpty ?? false
                      ? t.description
                      : description?.trim() ?? t.description,
                )
              : t,
        )
        .toList();
    emit(state.copyWith(tasks: updated));
  }

  void toggleDone(String id) {
    final now = DateTime.now();
    final updated = state.tasks
        .map(
          (t) => t.id == id ? t.copyWith(isDone: !t.isDone, completedAt: t.isDone ? null : now) : t,
        )
        .toList();
    emit(state.copyWith(tasks: updated));
  }

  void deleteTask(String id) {
    emit(state.copyWith(tasks: state.tasks.where((t) => t.id != id).toList()));
  }

  List<Task> get newTasks =>
      state.tasks.where((t) => !t.isDone).sortedBy((t) => t.createdAt).reversed.toList();

  List<Task> get doneTasks => state.tasks
      .where((t) => t.isDone)
      .sortedBy((t) => t.completedAt ?? t.createdAt)
      .reversed
      .toList();

  int get totalTasks => state.tasks.length;

  int get completedCount => state.tasks.where((t) => t.isDone).length;

  int get pendingCount => state.tasks.where((t) => !t.isDone).length;

  Map<DateTime, int> get completedPerDay {
    final map = <DateTime, int>{};
    for (final task in state.tasks.where((t) => t.isDone && t.completedAt != null)) {
      final day = DateTime(task.completedAt!.year, task.completedAt!.month, task.completedAt!.day);
      map[day] = (map[day] ?? 0) + 1;
    }
    final sortedKeys = map.keys.toList()..sort();
    return {for (final k in sortedKeys) k: map[k]!};
  }

  @override
  TaskState? fromJson(Map<String, dynamic> json) {
    try {
      final tasksJson = (json['tasks'] as List<dynamic>).cast<Map<String, dynamic>>();
      final tasks = tasksJson.map(Task.fromJson).toList();
      return TaskState(tasks: tasks);
    } catch (_) {
      return const TaskState();
    }
  }

  @override
  Map<String, dynamic>? toJson(TaskState state) {
    return {'tasks': state.tasks.map((t) => t.toJson()).toList()};
  }
}
