import 'package:cloud_firestore/cloud_firestore.dart';

class AppNotification {
  const AppNotification({
    required this.id,
    required this.groupId,
    required this.title,
    required this.message,
    required this.createdAt,
  });

  final String id;
  final String groupId;
  final String title;
  final String message;
  final DateTime createdAt;

  factory AppNotification.fromMap(String id, Map<String, dynamic> map) =>
      AppNotification(
        id: id,
        groupId: (map['groupId'] ?? '') as String,
        title: (map['title'] ?? '') as String,
        message: (map['message'] ?? '') as String,
        createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      );

  Map<String, dynamic> toMap() => {
        'groupId': groupId,
        'title': title,
        'message': message,
        'createdAt': Timestamp.fromDate(createdAt),
      };
}
