import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/events/data/repositories/event_repository_impl.dart';
import '../../features/events/domain/repositories/event_repository.dart';
import '../../features/groups/data/repositories/group_repository_impl.dart';
import '../../features/groups/domain/repositories/group_repository.dart';
import '../../features/members/data/repositories/member_repository_impl.dart';
import '../../features/members/domain/repositories/member_repository.dart';
import '../../features/notifications/data/repositories/notification_repository_impl.dart';
import '../../features/notifications/domain/repositories/notification_repository.dart';
import '../../features/polls/data/repositories/poll_repository_impl.dart';
import '../../features/polls/domain/repositories/poll_repository.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../services/messaging_service.dart';

// ---------- Firebase instances ----------
final firebaseAuthProvider = Provider<FirebaseAuth>((_) => FirebaseAuth.instance);
final firestoreProvider =
    Provider<FirebaseFirestore>((_) => FirebaseFirestore.instance);
final messagingProvider =
    Provider<FirebaseMessaging>((_) => FirebaseMessaging.instance);

// ---------- Services ----------
final authServiceProvider =
    Provider<AuthService>((ref) => AuthService(ref.watch(firebaseAuthProvider)));

final firestoreServiceProvider = Provider<FirestoreService>(
    (ref) => FirestoreService(ref.watch(firestoreProvider)));

final messagingServiceProvider = Provider<MessagingService>(
    (ref) => MessagingService(ref.watch(messagingProvider)));

// ---------- Repositories ----------
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepositoryImpl(
    authService: ref.watch(authServiceProvider),
    firestore: ref.watch(firestoreServiceProvider),
  ),
);

final groupRepositoryProvider = Provider<GroupRepository>(
    (ref) => GroupRepositoryImpl(ref.watch(firestoreServiceProvider)));

final eventRepositoryProvider = Provider<EventRepository>(
    (ref) => EventRepositoryImpl(ref.watch(firestoreServiceProvider)));

final pollRepositoryProvider = Provider<PollRepository>(
    (ref) => PollRepositoryImpl(ref.watch(firestoreServiceProvider)));

final memberRepositoryProvider = Provider<MemberRepository>(
    (ref) => MemberRepositoryImpl(ref.watch(firestoreServiceProvider)));

final notificationRepositoryProvider = Provider<NotificationRepository>(
    (ref) => NotificationRepositoryImpl(ref.watch(firestoreServiceProvider)));
