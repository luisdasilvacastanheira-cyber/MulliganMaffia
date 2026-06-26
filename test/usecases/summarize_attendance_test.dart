import 'package:flutter_test/flutter_test.dart';
import 'package:golfgroep/features/events/domain/entities/attendance.dart';
import 'package:golfgroep/features/events/domain/usecases/summarize_attendance.dart';

void main() {
  const summarize = SummarizeAttendance();

  Attendance att(String id, AttendanceStatus s) =>
      Attendance(id: id, eventId: 'e1', userId: id, status: s);

  test('telt aanwezig/misschien/afwezig correct', () {
    final records = [
      att('1', AttendanceStatus.present),
      att('2', AttendanceStatus.present),
      att('3', AttendanceStatus.maybe),
      att('4', AttendanceStatus.absent),
    ];

    final summary = summarize(records);

    expect(summary.present, 2);
    expect(summary.maybe, 1);
    expect(summary.absent, 1);
    expect(summary.total, 4);
  });

  test('lege lijst geeft nullen', () {
    final summary = summarize(const []);
    expect(summary.total, 0);
  });
}
