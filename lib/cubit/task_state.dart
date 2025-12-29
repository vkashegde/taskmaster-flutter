part of 'task_cubit.dart';

class TaskState {
  const TaskState({this.tasks = const []});

  final List<Task> tasks;

  TaskState copyWith({List<Task>? tasks}) {
    return TaskState(tasks: tasks ?? this.tasks);
  }
}
