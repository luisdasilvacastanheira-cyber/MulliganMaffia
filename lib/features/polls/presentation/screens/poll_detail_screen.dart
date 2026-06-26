import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../providers/poll_providers.dart';

class PollDetailScreen extends ConsumerWidget {
  const PollDetailScreen({super.key, required this.pollId});
  final String pollId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pollAsync = ref.watch(pollProvider(pollId));
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.pollDetails)),
      body: pollAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(message: e.toString()),
        data: (poll) {
          if (poll == null) {
            return const ErrorView(message: AppStrings.somethingWentWrong);
          }
          final myVote = ref.watch(myVoteProvider(pollId)).valueOrNull;
          final results = ref.watch(pollResultsProvider(pollId));
          final canVote = poll.isActive && myVote == null;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(poll.question,
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(
                poll.isActive
                    ? '${AppStrings.closesOn} ${DateFormatter.shortDate(poll.expiresAt)}'
                    : AppStrings.closed,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 20),
              ...poll.options.map((option) {
                final r = results?.options
                    .firstWhere((o) => o.option == option);
                final isMine = myVote?.selectedOption == option;
                return _OptionTile(
                  option: option,
                  count: r?.count ?? 0,
                  percentage: r?.percentage ?? 0,
                  isSelected: isMine,
                  showResults: !canVote,
                  onTap: canVote
                      ? () => ref.read(pollActionsProvider).vote(pollId, option)
                      : null,
                );
              }),
              const SizedBox(height: 12),
              if (results != null)
                Text(AppStrings.votesCount(results.totalVotes),
                    style: Theme.of(context).textTheme.bodySmall),
            ],
          );
        },
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.option,
    required this.count,
    required this.percentage,
    required this.isSelected,
    required this.showResults,
    this.onTap,
  });

  final String option;
  final int count;
  final double percentage;
  final bool isSelected;
  final bool showResults;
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    isSelected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    color: isSelected ? scheme.primary : scheme.outline,
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(option)),
                  if (showResults) Text('${percentage.toStringAsFixed(0)}%'),
                ],
              ),
              if (showResults) ...[
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: percentage / 100,
                    minHeight: 8,
                    backgroundColor: scheme.surfaceContainerHighest,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
