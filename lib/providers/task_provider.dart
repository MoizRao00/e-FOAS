import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/task_model.dart';
import '../services/task_service.dart';

final taskServiceProvider = Provider<TaskService>((ref) => TaskService());

class TaskFilter {
  final String? status;
  final String? priority;
  const TaskFilter({this.status, this.priority});
}

final taskFilterProvider =
StateProvider<TaskFilter>((_) => const TaskFilter());

final tasksProvider = StreamProvider<List<TaskModel>>((ref) {
  final f = ref.watch(taskFilterProvider);
  return ref.watch(taskServiceProvider).getTasks().map((list) {
    return list.where((t) {
      final matchStatus = f.status == null || t.status == f.status;
      final matchPriority = f.priority == null || t.priority == f.priority;
      return matchStatus && matchPriority;
    }).toList();
  });
});

final selectedTaskProvider = StateProvider<TaskModel?>((_) => null);