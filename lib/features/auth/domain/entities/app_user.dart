import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.createdAt,
    this.lastSelectedGroupId,
    this.handicap,
  });

  final String id;
  final String name;
  final String email;
  final DateTime createdAt;
  final String? lastSelectedGroupId;
  final double? handicap;

  factory AppUser.fromMap(String id, Map<String, dynamic> map) {
    return AppUser(
      id: id,
      name: (map['name'] ?? '') as String,
      email: (map['email'] ?? '') as String,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastSelectedGroupId: map['lastSelectedGroupId'] as String?,
      handicap: (map['handicap'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'email': email,
        'createdAt': Timestamp.fromDate(createdAt),
        'lastSelectedGroupId': lastSelectedGroupId,
        'handicap': handicap,
      };

  AppUser copyWith({String? lastSelectedGroupId}) => AppUser(
        id: id,
        name: name,
        email: email,
        createdAt: createdAt,
        lastSelectedGroupId: lastSelectedGroupId ?? this.lastSelectedGroupId,
        handicap: handicap,
      );
}
