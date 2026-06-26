import 'package:cloud_firestore/cloud_firestore.dart';

class Group {
  const Group({
    required this.id,
    required this.name,
    required this.description,
    required this.createdBy,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String description;
  final String createdBy;
  final DateTime createdAt;

  factory Group.fromMap(String id, Map<String, dynamic> map) => Group(
        id: id,
        name: (map['name'] ?? '') as String,
        description: (map['description'] ?? '') as String,
        createdBy: (map['createdBy'] ?? '') as String,
        createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      );

  Map<String, dynamic> toMap() => {
        'name': name,
        'description': description,
        'createdBy': createdBy,
        'createdAt': Timestamp.fromDate(createdAt),
      };
}
