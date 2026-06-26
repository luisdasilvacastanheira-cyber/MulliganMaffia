import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/entities/poll.dart';
import '../../domain/entities/vote.dart';
import '../../domain/usecases/calculate_poll_results.dart';

final calculatePollResultsProvider =
    Provider((_) => const CalculatePollResults());

final activePollsProvider =
    StreamProvider.family<List<Poll>, String>((ref, groupId) {
  return ref.watch(pollRepositoryProvider).watchActivePolls(groupId);
});

final pollProvider = StreamProvider.family<Poll?, String>((ref, pollId) {
  return ref.watch(pollRepositoryProvider).watchPoll(pollId);
});

final pollVotesProvider =
    StreamProvider.family<List<Vote>, String>((ref, pollId) {
  return ref.watch(pollRepositoryProvider).watchVotes(pollId);
});

final myVoteProvider = StreamProvider.family<Vote?, String>((ref, pollId) {
  final user = ref.watch(currentUserProvider).valueOrNull;
  if (user == null) return Stream.value(null);
  return ref.watch(pollRepositoryProvider).watchMyVote(pollId, user.id);
});

final pollResultsProvider =
    Provider.family<PollResults?, String>((ref, pollId) {
  final poll = ref.watch(pollProvider(pollId)).valueOrNull;
  if (poll == null) return null;
  final votes = ref.watch(pollVotesProvider(pollId)).valueOrNull ?? const [];
  return ref.watch(calculatePollResultsProvider)(poll, votes);
});

final pollActionsProvider = Provider((ref) => PollActions(ref));

class PollActions {
  PollActions(this._ref);
  final Ref _ref;

  Future<void> vote(String pollId, String option) async {
    final user = _ref.read(currentUserProvider).valueOrNull;
    if (user == null) return;
    await _ref.read(pollRepositoryProvider).castVote(
          pollId: pollId,
          userId: user.id,
          selectedOption: option,
        );
  }
}
