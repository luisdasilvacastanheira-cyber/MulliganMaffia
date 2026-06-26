import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/firestore_collections.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/errors/failure.dart';
import '../../../../services/firestore_service.dart';
import '../../domain/entities/group.dart';
import '../../domain/entities/membership.dart';
import '../../domain/repositories/group_repository.dart';

class GroupRepositoryImpl implements GroupRepository {
  GroupRepositoryImpl(this._fs);

  final FirestoreService _fs;

  @override
  Stream<List<Group>> watchUserGroups(String userId) {
    return _fs.memberships
        .where('userId', isEqualTo: userId)
        .snapshots()
        .asyncMap((memberSnap) async {
      final groupIds =
          memberSnap.docs.map((d) => d.data()['groupId'] as String).toList();
      if (groupIds.isEmpty) return <Group>[];

      // Firestore whereIn ondersteunt max 30 ids; voor de MVP volstaat dit.
      final chunks = _chunk(groupIds, 30);
      final groups = <Group>[];
      for (final chunk in chunks) {
        final snap = await _fs.groups
            .where(FieldPath.documentId, whereIn: chunk)
            .get();
        groups.addAll(snap.docs.map((d) => Group.fromMap(d.id, d.data())));
      }
      groups.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      return groups;
    });
  }

  @override
  Stream<int> watchMemberCount(String groupId) {
    return _fs.memberships
        .where('groupId', isEqualTo: groupId)
        .snapshots()
        .map((snap) => snap.size);
  }

  @override
  Stream<Membership?> watchMembership(String groupId, String userId) {
    return _fs.memberships
        .doc(Fs.membershipId(groupId, userId))
        .snapshots()
        .map((snap) => snap.exists
            ? Membership.fromMap(snap.id, snap.data()!)
            : null);
  }

  @override
  Future<Result<void>> addMember({
    required String groupId,
    required String userId,
    required MemberRole role,
  }) async {
    try {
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

  List<List<T>> _chunk<T>(List<T> list, int size) => [
        for (var i = 0; i < list.length; i += size)
          list.sublist(i, i + size > list.length ? list.length : i + size)
      ];
}
