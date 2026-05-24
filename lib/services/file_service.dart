import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../core/constants/app_constants.dart';
import '../models/file_model.dart';
import 'audit_service.dart';
import 'notification_service.dart';

class FileService {
  final _db      = FirebaseFirestore.instance;
  final _uuid    = const Uuid();
  final _audit   = AuditService();
  final _notifications = NotificationService();

  // ── Stream all files ────────────────────────────────────────────────────────
  Stream<List<FileModel>> getFiles() {
    return _db
        .collection(AppConstants.colFiles)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map(FileModel.fromFirestore).toList());
  }

  // ── Create file (Physical Tracking with Sequential ID) ─────────────────────
  Future<FileModel> createFile({
    required String title,
    required String category,
    required String description,
    required String department,
    required String createdBy,
    required String createdByName,
    String? assignedTo,
    String? assignedToName,
  }) async {
    final counterRef = _db.collection(AppConstants.colCounters).doc('file_counter');
    
    // Stable sequential ID logic for Windows
    final snapshot = await counterRef.get();
    int nextCount = 1;
    
    if (snapshot.exists) {
      nextCount = (snapshot.data()?['current'] ?? 0) + 1;
    }
    
    // Update the counter in background
    await counterRef.set({'current': nextCount});
    
    final String sequentialId = nextCount.toString().padLeft(4, '0');

    final now = DateTime.now();
    final model = FileModel(
      id:             sequentialId,
      title:          title,
      category:       category,
      description:    description,
      department:     department,
      status:         AppConstants.statusPending,
      createdBy:      createdBy,
      createdByName:  createdByName,
      assignedTo:     assignedTo,
      assignedToName: assignedToName,
      createdAt:      now,
      updatedAt:      now,
    );

    await _db.collection(AppConstants.colFiles).doc(sequentialId).set(model.toMap());
    
    await _audit.log(
      userId: createdBy,
      userName: createdByName,
      action: AuditAction.createFile,
      targetId: sequentialId,
      targetName: title,
    );

    return model;
  }

  // ── Update status ───────────────────────────────────────────────────────────
  Future<void> updateStatus({
    required String id,
    required String status,
    required String title,
    required String userId,
    required String userName,
  }) async {
    await _db.collection(AppConstants.colFiles).doc(id).update({
      'status':    status,
      'updatedAt': Timestamp.now(),
    });

    await _audit.log(
      userId: userId,
      userName: userName,
      action: AuditAction.updateFileStatus,
      targetId: id,
      targetName: '$title to $status',
    );
  }

  // ── Forward file ───────────────────────────────────────────────────────────
  Future<void> forwardFile({
    required String fileId,
    required String fromUser,
    required String fromUserName,
    required String fromDept,
    required String toUser,
    required String toUserName,
    required String toDept,
    required String remarks,
  }) async {
    final movement = FileMovement(
      fromUser:  fromUserName,
      toUser:    toUserName,
      fromDept:  fromDept,
      toDept:    toDept,
      remarks:   remarks,
      timestamp: DateTime.now(),
    );

    await _db.collection(AppConstants.colFiles).doc(fileId).update({
      'assignedTo':     toUser,
      'assignedToName': toUserName,
      'department':     toDept,
      'updatedAt':      Timestamp.now(),
      'movements':      FieldValue.arrayUnion([movement.toMap()]),
    });

    await _audit.log(
      userId: fromUser,
      userName: fromUserName,
      action: AuditAction.updateFileStatus,
      targetId: fileId,
      targetName: 'forwarded to $toUserName',
    );

    await _notifications.send(
      userId: toUser,
      title: 'New File Received',
      body: '$fromUserName forwarded a file: $remarks',
      type: 'file',
      targetId: fileId,
    );
  }

  // ── Delete file ─────────────────────────────────────────────────────────────
  Future<void> deleteFile(String id) =>
      _db.collection(AppConstants.colFiles).doc(id).delete();
}
