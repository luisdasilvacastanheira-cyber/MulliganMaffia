import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../shared/widgets/empty_view.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../groups/presentation/providers/group_providers.dart';
import '../providers/poll_providers.dart';
import '../widgets/poll_card.dart';

class PollOverviewScreen extends ConsumerWidget {
  const PollOverviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupId = ref.watch(activeGroupIdProvider);
    if (groupId == null) {
      return const EmptyView(message: AppStrings.noGroups);
    }
    final pollsAsync = ref.watch(activePollsProvider(groupId));
    return pollsAsync.when(
      loading: () => const LoadingView(),
      error: (e, _) => ErrorView(message: e.toString()),
      data: (polls) {
        if (polls.isEmpty) {
          return const EmptyView(
              message: AppStrings.noPolls, icon: Icons.how_to_vote_outlined);
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: polls.length,
          itemBuilder: (_, i) => PollCard(
            poll: polls[i],
            onTap: () => context.go(AppRoutes.pollDetailPath(polls[i].id)),
          ),
        );
      },
    );
  }
}
