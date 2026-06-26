import 'package:firebase_messaging/firebase_messaging.dart';

import '../core/constants/firestore_collections.dart';

/// Beheert Firebase Cloud Messaging: permissies, token en topic-subscriptions.
///
/// Werkelijke push-notificaties (server -> device) worden verzonden vanuit een
/// vertrouwde backend (bv. Cloud Functions) via het topic `group_{groupId}`.
/// De client subscribet op de topics van de groepen waar hij lid van is.
class MessagingService {
  MessagingService(this._messaging);

  final FirebaseMessaging _messaging;

  Future<void> requestPermission() async {
    await _messaging.requestPermission();
  }

  Future<String?> getToken() => _messaging.getToken();

  Future<void> subscribeToGroup(String groupId) =>
      _messaging.subscribeToTopic(Fs.groupTopic(groupId));

  Future<void> unsubscribeFromGroup(String groupId) =>
      _messaging.unsubscribeFromTopic(Fs.groupTopic(groupId));

  /// Subscribe op alle groepen van de gebruiker (aanroepen na login).
  Future<void> syncSubscriptions(List<String> groupIds) async {
    for (final id in groupIds) {
      await subscribeToGroup(id);
    }
  }

  Stream<RemoteMessage> get onMessage => FirebaseMessaging.onMessage;
}
