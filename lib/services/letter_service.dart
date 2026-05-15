import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../core/constants/app_constants.dart';
import '../models/letter_model.dart';
import '../models/note_model.dart';
import 'audit_service.dart';

class LetterService {
  final _db   = FirebaseFirestore.instance;
  final _uuid = const Uuid();
  final _audit = AuditService();

  // ── Stream Letters ──────────────────────────────────────────────────────────
  Stream<List<LetterModel>> getLetters({String? type, String? status}) {
    Query q = _db.collection(AppConstants.colLetters)
        .orderBy('createdAt', descending: true);

    if (type   != null) q = q.where('type',   isEqualTo: type);
    if (status != null) q = q.where('status', isEqualTo: status);

    return q.snapshots().map(
            (s) => s.docs.map(LetterModel.fromFirestore).toList());
  }

  // ── Create Letter ───────────────────────────────────────────────────────────
  Future<void> createLetter({
    required String subject,
    required String body,
    required String type,
    required String fromName,
    required String fromDept,
    required String toName,
    required String toDept,
    required String createdBy,
    required String createdByName,
  }) async {
    final id = _uuid.v4();
    final now = DateTime.now();

    // Generate a simple diary number (e.g., PITB-2023-XXXX)
    final diaryNumber = 'EF-${now.year}-${_uuid.v4().substring(0, 4).toUpperCase()}';

    final model = LetterModel(
      id:            id,
      diaryNumber:   diaryNumber,
      subject:       subject,
      body:          body,
      type:          type,
      fromName:      fromName,
      fromDept:      fromDept,
      toName:        toName,
      toDept:        toDept,
      status:        AppConstants.statusPending,
      createdBy:     createdBy,
      createdByName: createdByName,
      createdAt:      now,
      updatedAt:      now,
    );

    await _db.collection(AppConstants.colLetters).doc(id).set(model.toMap());

    // Log audit
    await _audit.log(
      userId: createdBy,
      userName: createdByName,
      action: AuditAction.createLetter,
      targetId: id,
      targetName: subject,
    );
  }

  // ── Delete Letter ───────────────────────────────────────────────────────────
  Future<void> deleteLetter(String id) async {
    await _db.collection(AppConstants.colLetters).doc(id).delete();
    // Also delete associated notes
    final notes = await _db.collection(AppConstants.colLetters).doc(id).collection('notes').get();
    for (var doc in notes.docs) {
      await doc.reference.delete();
    }
  }

  // ── Notes (Sub-collection) ─────────────────────────────────────────────────
  Stream<List<NoteModel>> getNotes(String letterId) {
    return _db.collection(AppConstants.colLetters)
        .doc(letterId)
        .collection('notes')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map(NoteModel.fromFirestore).toList());
  }

  Future<void> addNote({
    required String letterId,
    required String content,
    required String createdBy,
    required String createdByName,
    required String createdByRole,
  }) async {
    final id = _uuid.v4();
    final now = DateTime.now();

    final model = NoteModel(
      id:            id,
      letterId:      letterId,
      content:       content,
      createdBy:     createdBy,
      createdByName: createdByName,
      createdByRole: createdByRole,
      createdAt:      now,
    );

    await _db.collection(AppConstants.colLetters)
        .doc(letterId)
        .collection('notes')
        .doc(id)
        .set(model.toMap());

    // Update letter's updatedAt
    await _db.collection(AppConstants.colLetters).doc(letterId).update({
      'updatedAt': Timestamp.fromDate(now),
    });

    // Log audit
    await _audit.log(
      userId: createdBy,
      userName: createdByName,
      action: AuditAction.addNote,
      targetId: letterId,
      targetName: 'Note: ${content.substring(0, content.length > 20 ? 20 : content.length)}...',
    );
  }
}
