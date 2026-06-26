import '../../../../core/errors/result.dart';
import '../entities/attendance.dart';
import '../entities/golf_event.dart';

abstract interface class EventRepository {
  /// Komende evenementen voor een groep (datum >= nu), oplopend.
  Stream<List<GolfEvent>> watchUpcomingEvents(String groupId);

  Stream<GolfEvent?> watchEvent(String eventId);

  /// Alle aanwezigheidsrecords van een evenement.
  Stream<List<Attendance>> watchAttendance(String eventId);

  /// Maak of werk de aanwezigheid van de gebruiker bij.
  Future<Result<void>> setAttendance({
    required String eventId,
    required String userId,
    required AttendanceStatus status,
  });

  Future<Result<void>> createEvent(GolfEvent event);
}
