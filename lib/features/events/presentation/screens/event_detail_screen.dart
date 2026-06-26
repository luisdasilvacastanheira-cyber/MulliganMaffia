import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../domain/entities/attendance.dart';
import '../providers/event_providers.dart';

class EventDetailScreen extends ConsumerWidget {
  const EventDetailScreen({super.key, required this.eventId});
  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventAsync = ref.watch(eventProvider(eventId));
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.eventDetails)),
      body: eventAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(message: e.toString()),
        data: (event) {
          if (event == null) {
            return const ErrorView(message: AppStrings.somethingWentWrong);
          }
          final myStatus = ref.watch(myAttendanceProvider(eventId));
          final records = ref.watch(eventAttendanceProvider(eventId)).valueOrNull ?? const [];
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _InfoRow(icon: Icons.golf_course, label: AppStrings.course, value: event.course),
              _InfoRow(icon: Icons.calendar_today, label: AppStrings.date, value: DateFormatter.day(event.date)),
              _InfoRow(icon: Icons.schedule, label: AppStrings.teeTime, value: event.teeTime),
              if (event.notes.isNotEmpty)
                _InfoRow(icon: Icons.notes, label: AppStrings.notes, value: event.notes),
              const SizedBox(height: 16),
              _AttendanceButtons(
                current: myStatus,
                onSelected: (s) =>
                    ref.read(eventActionsProvider).setStatus(eventId, s),
              ),
              const SizedBox(height: 24),
              _ParticipantSection(
                  title: AppStrings.present,
                  status: AttendanceStatus.present,
                  records: records),
              _ParticipantSection(
                  title: AppStrings.maybe,
                  status: AttendanceStatus.maybe,
                  records: records),
              _ParticipantSection(
                  title: AppStrings.absent,
                  status: AttendanceStatus.absent,
                  records: records),
            ],
          );
        },
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.labelSmall),
                Text(value, style: Theme.of(context).textTheme.bodyLarge),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AttendanceButtons extends StatelessWidget {
  const _AttendanceButtons({required this.current, required this.onSelected});
  final AttendanceStatus? current;
  final ValueChanged<AttendanceStatus> onSelected;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<AttendanceStatus>(
      segments: const [
        ButtonSegment(value: AttendanceStatus.present, label: Text(AppStrings.present), icon: Icon(Icons.check)),
        ButtonSegment(value: AttendanceStatus.maybe, label: Text(AppStrings.maybe), icon: Icon(Icons.help_outline)),
        ButtonSegment(value: AttendanceStatus.absent, label: Text(AppStrings.absent), icon: Icon(Icons.close)),
      ],
      selected: current == null ? <AttendanceStatus>{} : {current!},
      emptySelectionAllowed: true,
      onSelectionChanged: (s) {
        if (s.isNotEmpty) onSelected(s.first);
      },
    );
  }
}

class _ParticipantSection extends ConsumerWidget {
  const _ParticipantSection({
    required this.title,
    required this.status,
    required this.records,
  });
  final String title;
  final AttendanceStatus status;
  final List<Attendance> records;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ids = records.where((r) => r.status == status).map((r) => r.userId).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 4),
          child: Text('$title (${ids.length})',
              style: Theme.of(context).textTheme.titleSmall),
        ),
        if (ids.isEmpty)
          const Text('—')
        else
          ...ids.map((id) => _MemberName(userId: id)),
      ],
    );
  }
}

/// Toont de naam bij een userId (los van de ledenlijst van de groep).
class _MemberName extends ConsumerWidget {
  const _MemberName({required this.userId});
  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Eenvoudige weergave; in een uitgebreidere versie cache je gebruikersnamen.
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          const Icon(Icons.person_outline, size: 18),
          const SizedBox(width: 8),
          Text(userId),
        ],
      ),
    );
  }
}
