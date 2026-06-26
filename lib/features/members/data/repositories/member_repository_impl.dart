import '../../../../core/constants/firestore_collections.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/result.dart';
import '../../../../services/firestore_service.dart';
import '../../../groups/domain/entities/membership.dart';
import '../../domain/entities/member.dart';
import '../../domain/repositories/member_repository.dart';

class MemberRepositoryImpl implements MemberRepository {
  MemberRepositoryImpl(this._fs);

  final FirestoreService _fs;

  @override
  Stream<List<Member>> watchMembers(String groupId) {
    return _fs.memberships
        .where('groupId', isEqualTo: groupId)
        .snapshots()
        .asyncMap((snap) async {
      final members = <Member>[];
      for (final doc in snap.docs) {
        final m = Membership.fromMap(doc.id, doc.data());
        final userSnap = await _fs.users.doc(m.userId).get();
        final data = userSnap.data() ?? const {};
        members.add(Member(
          userId: m.userId,
          name: (data['name'] ?? data['email'] ?? '?') as String,
          email: (data['email'] ?? '') as String,
          role: m.role,
          handicap: (data['handicap'] as num?)?.toDouble(),
        ));
      }
      members.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      return members;
    });
  }

  @override
  Future<Result<void>> addMemberByEmail({
    required String groupId,
    required String email,
    required MemberRole role,
  }) async {
    try {
      // Zoek bestaand gebruikersaccount op e-mail.
      final query =
          await _fs.users.where('email', isEqualTo: email.trim()).limit(1).get();
      if (query.docs.isEmpty) {
        return const ResultFailure(
            ServerFailure('Geen gebruiker gevonden met dit e-mailadres.'));
      }
      final userId = query.docs.first.id;
      final id = Fs.membershipId(groupId, userId);
      await _fs.memberships.doc(id).set(
            Membership(id: id, groupId: groupId, userId: userId, role: role)
                .toMap(),
          );
      return const Success(null);
    } catch (_) {
      return const ResultFailure(UnknownFailure());
    }
  }
}
