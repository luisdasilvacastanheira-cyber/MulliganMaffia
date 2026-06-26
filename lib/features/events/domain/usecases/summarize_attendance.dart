import '../entities/attendance.dart';

class AttendanceSummary {
  const AttendanceSummary({
    required this.present,
    required this.maybe,
    required this.absent,
  });

  final int present;
  final int maybe;
  final int absent;

  int get total => present + maybe + absent;
}

/// Pure functie: telt aanwezigheidsstatussen. Geen Firebase nodig -> testbaar.
class SummarizeAttendance {
  const SummarizeAttendance();

  AttendanceSummary call(List<Attendance> records) {
    var present = 0, maybe = 0, absent = 0;
    for (final r in records) {
      switch (r.status) {
        case AttendanceStatus.present:
          present++;
        case AttendanceStatus.maybe:
          maybe++;
        case AttendanceStatus.absent:
          absent++;
      }
    }
    return AttendanceSummary(present: present, maybe: maybe, absent: absent);
  }
}
