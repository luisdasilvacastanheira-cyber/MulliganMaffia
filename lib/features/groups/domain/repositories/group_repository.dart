import '../../../../core/errors/result.dart';
import '../entities/group.dart';
import '../entities/membership.dart';

abstract interface class GroupRepository {
  /// Groepen waar de gebruiker lid van is (live).
  Stream<List<Group>> watchUserGroups(String userId);

  /// Aantal leden in een groep (live).
  Stream<int> watchMemberCount(String groupId);

  /// Rol van de gebruiker binnen een groep (null als geen lid).
  Stream<Membership?> watchMembership(String groupId, String userId);

  Future<Result<void>> addMember({
    required String groupId,
    required String userId,
    required MemberRole role,
  });
}
