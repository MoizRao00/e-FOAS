import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';
import '../core/constants/app_constants.dart';
import '../models/file_model.dart';
import 'audit_service.dart';

class FileService {
  final _db      = FirebaseFirestore.instance;
  final _storage = FirebaseStorage.instance;
  final _uuid    = const Uuid();
  final _audit   = AuditService();

  // ── Stream all files ────────────────────────────────────────────────────────
  Stream<List<FileModel>> getFiles({String? status, String? category}) {
    Query q = _db
        .collection(AppConstants.colFiles)
        .orderBy('createdAt', descending: true);
    if (status   != null) q = q.where('status',   isEqualTo: status);
    if (category != null) q = q.where('category', isEqualTo: category);
    return q.snapshots().map(
            (s) => s.docs.map(FileModel.fromFirestore).toList());
  }

  // ── Create file ─────────────────────────────────────────────────────────────
  Future<FileModel> createFile({
    required String title,
    required String category,
    required String description,
    required String department,
    required String createdBy,
    required String createdByName,
    String? assignedTo,
    String? assignedToName,
    String? localFilePath,
  }) async {
    final id = _uuid.v4();
    String? fileUrl;

    if (localFilePath != null) {
      final file     = File(localFilePath);
      final fileName = localFilePath.split('\\').last;
      final ref      = _storage.ref('files/$id/$fileName');
      await ref.putFile(file);
      fileUrl = await ref.getDownloadURL();
    }

    final now   = DateTime.now();
    final model = FileModel(
      id:             id,
      title:          title,
      category:       category,
      description:    description,
      department:     department,
      status:         AppConstants.statusPending,
      createdBy:      createdBy,
      createdByName:  createdByName,
      assignedTo:     assignedTo,
      assignedToName: assignedToName,
      fileUrl:        fileUrl,
      qrData:         'efoas://file/$id',
      createdAt:      now,
      updatedAt:      now,
    );

    await _db.collection(AppConstants.colFiles).doc(id).set(model.toMap());
    
    // Log audit
    await _audit.log(
      userId: createdBy,
      userName: createdByName,
      action: AuditAction.createFile,
      targetId: id,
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
  }

  // ── Delete file ─────────────────────────────────────────────────────────────
  Future<void> deleteFile(String id) =>
      _db.collection(AppConstants.colFiles).doc(id).delete();
}