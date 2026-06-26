import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../domain/entities/app_notification.dart';

final notificationsProvider =
    StreamProvider.family<List<AppNotification>, String>((ref, groupId) {
  return ref.watch(notificationRepositoryProvider).watchNotifications(groupId);
});

final latestNotificationProvider =
    StreamProvider.family<AppNotification?, String>((ref, groupId) {
  return ref.watch(notificationRepositoryProvider).watchLatest(groupId);
});
