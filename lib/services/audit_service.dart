import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../core/constants/app_constants.dart';

enum AuditAction {
  createFile,
  updateFileStatus,
  deleteFile,
  createLetter,
  addNote,
  deleteLetter,
  createTask,
  updateTaskStatus,
  createMeeting,
}

class AuditService {
  final _db = FirebaseFirestore.instance;
  final _uuid = const Uuid();

  Future<void> log({
    required String userId,
    required String userName,
    required AuditAction action,
    required String targetId,
    required String targetName,
    Map<String, dynamic>? metadata,
  }) async {
    final id = _uuid.v4();
    
    // Map action to human readable string
    final actionStr = switch (action) {
      AuditAction.createFile       => 'created file',
      AuditAction.updateFileStatus => 'updated status of',
      AuditAction.deleteFile       => 'deleted file',
      AuditAction.createLetter     => 'created letter',
      AuditAction.addNote          => 'added a note to',
      AuditAction.deleteLetter     => 'deleted letter',
      AuditAction.createTask       => 'assigned task',
      AuditAction.updateTaskStatus => 'updated task',
      AuditAction.createMeeting    => 'scheduled meeting',
    };

    await _db.collection(AppConstants.colAudit).doc(id).set({
      'userId':     userId,
      'userName':   userName,
      'action':     actionStr,
      'targetId':   targetId,
      'targetName': targetName,
      'metadata':   metadata,
      'timestamp':  FieldValue.serverTimestamp(),
    });
  }

  Stream<List<Map<String, dynamic>>> getRecentLogs({int limit = 10, String? userId}) {
    Query q = _db.collection(AppConstants.colAudit);
    
    if (userId != null) {
      q = q.where('userId', isEqualTo: userId);
    }
    
    q = q.orderBy('timestamp', descending: true);

    return q.limit(limit)
        .snapshots()
        .map((s) => s.docs.map((d) => d.data() as Map<String, dynamic>).toList());
  }
}
