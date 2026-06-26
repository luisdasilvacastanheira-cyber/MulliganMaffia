import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/errors/result.dart';
import '../../../../services/firestore_service.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/repositories/notification_repository.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  NotificationRepositoryImpl(this._fs);

  final FirestoreService _fs;

  @override
  Stream<List<AppNotification>> watchNotifications(String groupId) {
    return _fs.notifications
        .where('groupId', isEqualTo: groupId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => AppNotification.fromMap(d.id, d.data())).toList());
  }

  @override
  Stream<AppNotification?> watchLatest(String groupId) {
    return _fs.notifications
        .where('groupId', isEqualTo: groupId)
        .orderBy('createdAt', descending: true)
        .limit(1)
        .snapshots()
        .map((snap) => snap.docs.isEmpty
            ? null
            : AppNotification.fromMap(snap.docs.first.id, snap.docs.first.data()));
  }

  @override
  Future<Result<void>> send({
    required String groupId,
    required String title,
    required String message,
  }) async {
    try {
      await _fs.notifications.add({
        'groupId': groupId,
        'title': title,
        'message': message,
        'createdAt': Timestamp.now(),
      });
      // NB: het feitelijke FCM-bericht naar devices wordt door een backend
      // (Cloud Function op deze collectie) verstuurd naar topic group_{groupId}.
      return const Success(null);
    } catch (_) {
      return const ResultFailure(UnknownFailure());
    }
  }
}
