import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../shared/widgets/empty_view.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../groups/presentation/providers/group_providers.dart';
import '../providers/event_providers.dart';
import '../widgets/event_card.dart';

class AgendaScreen extends ConsumerWidget {
  const AgendaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupId = ref.watch(activeGroupIdProvider);
    if (groupId == null) {
      return const EmptyView(message: AppStrings.noGroups);
    }
    final eventsAsync = ref.watch(upcomingEventsProvider(groupId));
    return eventsAsync.when(
      loading: () => const LoadingView(),
      error: (e, _) => ErrorView(message: e.toString()),
      data: (events) {
        if (events.isEmpty) {
          return const EmptyView(
              message: AppStrings.noEvents, icon: Icons.event_busy_outlined);
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: events.length,
          itemBuilder: (_, i) {
            final event = events[i];
            final myStatus = ref.watch(myAttendanceProvider(event.id));
            return EventCard(
              event: event,
              myStatus: myStatus,
              onTap: () => context.go(AppRoutes.eventDetailPath(event.id)),
            );
          },
        );
      },
    );
  }
}
