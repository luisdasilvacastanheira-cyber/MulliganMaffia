import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/entities/attendance.dart';
import '../../domain/entities/golf_event.dart';
import '../../domain/usecases/summarize_attendance.dart';

final summarizeAttendanceProvider =
    Provider((_) => const SummarizeAttendance());

/// Komende evenementen voor de actieve groep.
final upcomingEventsProvider =
    StreamProvider.family<List<GolfEvent>, String>((ref, groupId) {
  return ref.watch(eventRepositoryProvider).watchUpcomingEvents(groupId);
});

final eventProvider =
    StreamProvider.family<GolfEvent?, String>((ref, eventId) {
  return ref.watch(eventRepositoryProvider).watchEvent(eventId);
});

final eventAttendanceProvider =
    StreamProvider.family<List<Attendance>, String>((ref, eventId) {
  return ref.watch(eventRepositoryProvider).watchAttendance(eventId);
});

final attendanceSummaryProvider =
    Provider.family<AttendanceSummary, String>((ref, eventId) {
  final records = ref.watch(eventAttendanceProvider(eventId)).valueOrNull ?? const [];
  return ref.watch(summarizeAttendanceProvider)(records);
});

/// Eigen status van de gebruiker voor een evenement (null = nog niet gereageerd).
final myAttendanceProvider =
    Provider.family<AttendanceStatus?, String>((ref, eventId) {
  final user = ref.watch(currentUserProvider).valueOrNull;
  final records = ref.watch(eventAttendanceProvider(eventId)).valueOrNull ?? const [];
  for (final r in records) {
    if (r.userId == user?.id) return r.status;
  }
  return null;
});

/// Controller om aanwezigheid te zetten.
final eventActionsProvider = Provider((ref) => EventActions(ref));

class EventActions {
  EventActions(this._ref);
  final Ref _ref;

  Future<void> setStatus(String eventId, AttendanceStatus status) async {
    final user = _ref.read(currentUserProvider).valueOrNull;
    if (user == null) return;
    await _ref.read(eventRepositoryProvider).setAttendance(
          eventId: eventId,
          userId: user.id,
          status: status,
        );
  }
}
