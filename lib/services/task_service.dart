import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../core/constants/app_constants.dart';
import '../models/task_model.dart';

class TaskService {
  final _db   = FirebaseFirestore.instance;
  final _uuid = const Uuid();

  Stream<List<TaskModel>> getTasks({String? status, String? priority}) {
    Query q = _db
        .collection(AppConstants.colTasks)
        .orderBy('createdAt', descending: true);
    if (status   != null) q = q.where('status',   isEqualTo: status);
    if (priority != null) q = q.where('priority', isEqualTo: priority);
    return q.snapshots().map(
            (s) => s.docs.map(TaskModel.fromFirestore).toList());
  }

  Future<TaskModel> createTask({
    required String title,
    required String description,
    required String priority,
    required String department,
    required String assignedTo,
    required String assignedToName,
    required String createdBy,
    required String createdByName,
    required DateTime dueDate,
  }) async {
    final id  = _uuid.v4();
    final now = DateTime.now();
    final model = TaskModel(
      id:             id,
      title:          title,
      description:    description,
      priority:       priority,
      status:         'pending',
      assignedTo:     assignedTo,
      assignedToName: assignedToName,
      createdBy:      createdBy,
      createdByName:  createdByName,
      department:     department,
      dueDate:        dueDate,
      createdAt:      now,
      updatedAt:      now,
    );
    await _db.collection(AppConstants.colTasks).doc(id).set(model.toMap());
    return model;
  }

  Future<void> updateStatus(String id, String status) async {
    await _db.collection(AppConstants.colTasks).doc(id).update({
      'status':    status,
      'updatedAt': Timestamp.now(),
    });
  }

  Future<void> deleteTask(String id) =>
      _db.collection(AppConstants.colTasks).doc(id).delete();
}