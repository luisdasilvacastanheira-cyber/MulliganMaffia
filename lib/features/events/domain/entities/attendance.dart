enum AttendanceStatus {
  present,
  maybe,
  absent;

  static AttendanceStatus? fromString(String? value) => switch (value) {
        'present' => AttendanceStatus.present,
        'maybe' => AttendanceStatus.maybe,
        'absent' => AttendanceStatus.absent,
        _ => null,
      };

  String get asString => name;
}

class Attendance {
  const Attendance({
    required this.id,
    required this.eventId,
    required this.userId,
    required this.status,
  });

  final String id;
  final String eventId;
  final String userId;
  final AttendanceStatus status;

  factory Attendance.fromMap(String id, Map<String, dynamic> map) => Attendance(
        id: id,
        eventId: (map['eventId'] ?? '') as String,
        userId: (map['userId'] ?? '') as String,
        status: AttendanceStatus.fromString(map['status'] as String?) ??
            AttendanceStatus.absent,
      );

  Map<String, dynamic> toMap() => {
        'eventId': eventId,
        'userId': userId,
        'status': status.asString,
      };
}
