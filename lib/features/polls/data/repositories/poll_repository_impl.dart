import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/firestore_collections.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/result.dart';
import '../../../../services/firestore_service.dart';
import '../../domain/entities/poll.dart';
import '../../domain/entities/vote.dart';
import '../../domain/repositories/poll_repository.dart';

class PollRepositoryImpl implements PollRepository {
  PollRepositoryImpl(this._fs);

  final FirestoreService _fs;

  @override
  Stream<List<Poll>> watchActivePolls(String groupId) {
    return _fs.polls
        .where('groupId', isEqualTo: groupId)
        .where('closed', isEqualTo: false)
        .where('expiresAt', isGreaterThan: Timestamp.now())
        .orderBy('expiresAt')
        .snapshots()
        .map((snap) => snap.docs.map((d) => Poll.fromMap(d.id, d.data())).toList());
  }

  @override
  Stream<Poll?> watchPoll(String pollId) {
    return _fs.polls.doc(pollId).snapshots().map(
        (snap) => snap.exists ? Poll.fromMap(snap.id, snap.data()!) : null);
  }

  @override
  Stream<List<Vote>> watchVotes(String pollId) {
    return _fs.votes
        .where('pollId', isEqualTo: pollId)
        .snapshots()
        .map((snap) => snap.docs.map((d) => Vote.fromMap(d.id, d.data())).toList());
  }

  @override
  Stream<Vote?> watchMyVote(String pollId, String userId) {
    return _fs.votes
        .doc(Fs.voteId(pollId, userId))
        .snapshots()
        .map((snap) => snap.exists ? Vote.fromMap(snap.id, snap.data()!) : null);
  }

  @override
  Future<Result<void>> castVote({
    required String pollId,
    required String userId,
    required String selectedOption,
  }) async {
    try {
      final id = Fs.voteId(pollId, userId);
      await _fs.votes.doc(id).set(
            Vote(
              id: id,
              pollId: pollId,
              userId: userId,
              selectedOption: selectedOption,
            ).toMap(),
          );
      return const Success(null);
    } catch (_) {
      return const ResultFailure(UnknownFailure());
    }
  }

  @override
  Future<Result<void>> createPoll(Poll poll) async {
    try {
      await _fs.polls.add(poll.toMap());
      return const Success(null);
    } catch (_) {
      return const ResultFailure(UnknownFailure());
    }
  }

  @override
  Future<Result<void>> closePoll(String pollId) async {
    try {
      await _fs.polls.doc(pollId).update({'closed': true});
      return const Success(null);
    } catch (_) {
      return const ResultFailure(UnknownFailure());
    }
  }
}
