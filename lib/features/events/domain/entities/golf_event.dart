import 'package:cloud_firestore/cloud_firestore.dart';

class GolfEvent {
  const GolfEvent({
    required this.id,
    required this.groupId,
    required this.course,
    required this.date,
    required this.teeTime,
    required this.notes,
    required this.createdBy,
  });

  final String id;
  final String groupId;
  final String course;
  final DateTime date;
  final String teeTime;
  final String notes;
  final String createdBy;

  factory GolfEvent.fromMap(String id, Map<String, dynamic> map) => GolfEvent(
        id: id,
        groupId: (map['groupId'] ?? '') as String,
        course: (map['course'] ?? '') as String,
        date: (map['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
        teeTime: (map['teeTime'] ?? '') as String,
        notes: (map['notes'] ?? '') as String,
        createdBy: (map['createdBy'] ?? '') as String,
      );

  Map<String, dynamic> toMap() => {
        'groupId': groupId,
        'course': course,
        'date': Timestamp.fromDate(date),
        'teeTime': teeTime,
        'notes': notes,
        'createdBy': createdBy,
      };
}
