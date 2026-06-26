import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/widgets/empty_view.dart';
import '../../../events/presentation/providers/event_providers.dart';
import '../../../groups/presentation/providers/group_providers.dart';
import '../../../notifications/presentation/providers/notification_providers.dart';
import '../providers/dashboard_providers.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupId = ref.watch(activeGroupIdProvider);
    if (groupId == null) {
      return const EmptyView(message: AppStrings.noGroups);
    }

    final nextEvent = ref.watch(nextEventProvider(groupId));
    final openPolls = ref.watch(openPollCountProvider(groupId));
    final memberCount =
        ref.watch(groupMemberCountProvider(groupId)).valueOrNull ?? 0;
    final latest = ref.watch(latestNotificationProvider(groupId)).valueOrNull;
    final summary = nextEvent == null
        ? null
        : ref.watch(attendanceSummaryProvider(nextEvent.id));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _SectionCard(
          icon: Icons.golf_course,
          title: AppStrings.nextPlayDay,
          onTap: nextEvent == null
              ? null
              : () => context.go(AppRoutes.eventDetailPath(nextEvent.id)),
          child: nextEvent == null
              ? const Text(AppStrings.noUpcomingEvent)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(nextEvent.course,
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text('${DateFormatter.day(nextEvent.date)} · ${nextEvent.teeTime}'),
                    const SizedBox(height: 8),
                    Text(AppStrings.attendingCount(
                        summary?.present ?? 0, memberCount)),
                  ],
                ),
        ),
        _SectionCard(
          icon: Icons.how_to_vote,
          title: AppStrings.openPolls,
          onTap: () => context.go(AppRoutes.polls),
          child: Text('$openPolls'),
        ),
        _SectionCard(
          icon: Icons.campaign_outlined,
          title: AppStrings.latestMessage,
          onTap: () => context.go(AppRoutes.notifications),
          child: latest == null
              ? const Text(AppStrings.noMessages)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(latest.title,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(latest.message, maxLines: 2, overflow: TextOverflow.ellipsis),
                  ],
                ),
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.title,
    required this.child,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: scheme.primary),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title.toUpperCase(),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            letterSpacing: 0.6)),
                    const SizedBox(height: 6),
                    DefaultTextStyle.merge(
                      style: Theme.of(context).textTheme.bodyMedium!,
                      child: child,
                    ),
                  ],
                ),
              ),
              if (onTap != null) const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
