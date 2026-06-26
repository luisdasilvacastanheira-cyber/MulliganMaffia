import '../../../../core/errors/result.dart';
import '../entities/app_notification.dart';

abstract interface class NotificationRepository {
  Stream<List<AppNotification>> watchNotifications(String groupId);

  /// Laatste melding voor het dashboard (of null).
  Stream<AppNotification?> watchLatest(String groupId);

  Future<Result<void>> send({
    required String groupId,
    required String title,
    required String message,
  });
}
