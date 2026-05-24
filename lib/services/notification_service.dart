import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../core/constants/app_constants.dart';
import '../models/notification_model.dart';

class NotificationService {
  final _db = FirebaseFirestore.instance;
  final _uuid = const Uuid();

  Stream<List<NotificationModel>> getNotifications(String userId) {
    return _db
        .collection(AppConstants.colNotifications)
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .limit(20)
        .snapshots()
        .map((s) => s.docs.map(NotificationModel.fromFirestore).toList());
  }

  Future<void> send({
    required String userId,
    required String title,
    required String body,
    required String type,
    required String targetId,
  }) async {
    final id = _uuid.v4();
    final model = NotificationModel(
      id: id,
      userId: userId,
      title: title,
      body: body,
      type: type,
      targetId: targetId,
      isRead: false,
      createdAt: DateTime.now(),
    );
    await _db.collection(AppConstants.colNotifications).doc(id).set(model.toMap());
  }

  Future<void> markAsRead(String id) async {
    await _db.collection(AppConstants.colNotifications).doc(id).update({'isRead': true});
  }

  Future<void> markAllAsRead(String userId) async {
    final batch = _db.batch();
    final snapshots = await _db
        .collection(AppConstants.colNotifications)
        .where('userId', isEqualTo: userId)
        .where('isRead', isEqualTo: false)
        .get();

    for (var doc in snapshots.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }
}
