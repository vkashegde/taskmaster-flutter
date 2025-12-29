import 'package:freezed_annotation/freezed_annotation.dart';

part 'task.freezed.dart';
part 'task.g.dart';

@freezed
class Task with _$Task {
  const Task._();

  const factory Task({
    required String id,
    required String title,
    String? description,
    @Default(false) bool isDone,
    required DateTime createdAt,
    DateTime? completedAt,
  }) = _Task;

  factory Task.create({
    required String title,
    String? description,
  }) {
    final now = DateTime.now();
    return Task(
      id: '${now.microsecondsSinceEpoch}-${title.hashCode}',
      title: title.trim(),
      description: description?.trim(),
      createdAt: now,
    );
  }

  double get completionLatencyHours {
    if (completedAt == null) return 0;
    return completedAt!.difference(createdAt).inMinutes / 60.0;
  }

  factory Task.fromJson(Map<String, dynamic> json) => _$TaskFromJson(json);
}


