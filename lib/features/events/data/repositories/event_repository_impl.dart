import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/firestore_collections.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/result.dart';
import '../../../../services/firestore_service.dart';
import '../../domain/entities/attendance.dart';
import '../../domain/entities/golf_event.dart';
import '../../domain/repositories/event_repository.dart';

class EventRepositoryImpl implements EventRepository {
  EventRepositoryImpl(this._fs);

  final FirestoreService _fs;

  @override
  Stream<List<GolfEvent>> watchUpcomingEvents(String groupId) {
    return _fs.events
        .where('groupId', isEqualTo: groupId)
        .where('date', isGreaterThanOrEqualTo: Timestamp.now())
        .orderBy('date')
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => GolfEvent.fromMap(d.id, d.data())).toList());
  }

  @override
  Stream<GolfEvent?> watchEvent(String eventId) {
    return _fs.events.doc(eventId).snapshots().map(
        (snap) => snap.exists ? GolfEvent.fromMap(snap.id, snap.data()!) : null);
  }

  @override
  Stream<List<Attendance>> watchAttendance(String eventId) {
    return _fs.attendance
        .where('eventId', isEqualTo: eventId)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => Attendance.fromMap(d.id, d.data())).toList());
  }

  @override
  Future<Result<void>> setAttendance({
    required String eventId,
    required String userId,
    required AttendanceStatus status,
  }) async {
    try {
      final id = Fs.attendanceId(eventId, userId);
      await _fs.attendance.doc(id).set(
            Attendance(id: id, eventId: eventId, userId: userId, status: status)
                .toMap(),
          );
      return const Success(null);
    } catch (_) {
      return const ResultFailure(UnknownFailure());
    }
  }

  @override
  Future<Result<void>> createEvent(GolfEvent event) async {
    try {
      await _fs.events.add(event.toMap());
      // TODO(notificatie): trigger NotificationService.notifyNewEvent vanaf de
      // aanroepende provider/usecase zodat leden een melding krijgen.
      return const Success(null);
    } catch (_) {
      return const ResultFailure(UnknownFailure());
    }
  }
}
