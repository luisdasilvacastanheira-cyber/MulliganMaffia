import '../../../../core/errors/result.dart';
import '../entities/poll.dart';
import '../entities/vote.dart';

abstract interface class PollRepository {
  Stream<List<Poll>> watchActivePolls(String groupId);
  Stream<Poll?> watchPoll(String pollId);
  Stream<List<Vote>> watchVotes(String pollId);

  /// Eigen stem van de gebruiker (live) - null als nog niet gestemd.
  Stream<Vote?> watchMyVote(String pollId, String userId);

  Future<Result<void>> castVote({
    required String pollId,
    required String userId,
    required String selectedOption,
  });

  Future<Result<void>> createPoll(Poll poll);
  Future<Result<void>> closePoll(String pollId);
}
