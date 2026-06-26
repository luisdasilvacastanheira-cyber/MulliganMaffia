import 'package:cloud_firestore/cloud_firestore.dart';

class Poll {
  const Poll({
    required this.id,
    required this.groupId,
    required this.question,
    required this.options,
    required this.expiresAt,
    required this.createdBy,
    required this.closed,
  });

  final String id;
  final String groupId;
  final String question;
  final List<String> options;
  final DateTime expiresAt;
  final String createdBy;
  final bool closed;

  /// Een poll is actief als hij niet handmatig gesloten is en nog niet verlopen.
  bool get isActive => !closed && expiresAt.isAfter(DateTime.now());

  factory Poll.fromMap(String id, Map<String, dynamic> map) => Poll(
        id: id,
        groupId: (map['groupId'] ?? '') as String,
        question: (map['question'] ?? '') as String,
        options: List<String>.from((map['options'] ?? const []) as List),
        expiresAt: (map['expiresAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        createdBy: (map['createdBy'] ?? '') as String,
        closed: (map['closed'] ?? false) as bool,
      );

  Map<String, dynamic> toMap() => {
        'groupId': groupId,
        'question': question,
        'options': options,
        'expiresAt': Timestamp.fromDate(expiresAt),
        'createdBy': createdBy,
        'closed': closed,
      };
}
