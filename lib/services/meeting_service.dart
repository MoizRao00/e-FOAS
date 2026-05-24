import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../core/constants/app_constants.dart';
import '../models/meeting_model.dart';
import 'audit_service.dart';

class MeetingService {
  final _db   = FirebaseFirestore.instance;
  final _uuid = const Uuid();
  final _audit = AuditService();

  Stream<List<MeetingModel>> getMeetings({String? status}) {
    Query q = _db
        .collection(AppConstants.colMeetings)
        .orderBy('dateTime', descending: true);
    if (status != null) q = q.where('status', isEqualTo: status);
    return q.snapshots().map(
            (s) => s.docs.map(MeetingModel.fromFirestore).toList());
  }

  Future<MeetingModel> createMeeting({
    required String       title,
    required DateTime     dateTime,
    required String       venue,
    required String       agenda,
    required List<String> participants,
    required String       createdBy,
    required String       createdByName,
  }) async {
    final id  = _uuid.v4();
    final now = DateTime.now();
    final model = MeetingModel(
      id:            id,
      title:         title,
      dateTime:      dateTime,
      venue:         venue,
      agenda:        agenda,
      minutes:       '',
      participants:  participants,
      status:        'scheduled',
      createdBy:     createdBy,
      createdByName: createdByName,
      createdAt:     now,
    );
    await _db.collection(AppConstants.colMeetings).doc(id).set(model.toMap());

    // Log audit
    await _audit.log(
      userId: createdBy,
      userName: createdByName,
      action: AuditAction.createMeeting,
      targetId: id,
      targetName: title,
    );

    return model;
  }

  Future<void> addMinutes(String id, String minutes) async {
    await _db.collection(AppConstants.colMeetings).doc(id).update({
      'minutes': minutes,
      'status':  'completed',
    });
  }

  Future<void> updateStatus(String id, String status) =>
      _db.collection(AppConstants.colMeetings).doc(id).update({'status': status});

  Future<void> deleteMeeting(String id) =>
      _db.collection(AppConstants.colMeetings).doc(id).delete();
}