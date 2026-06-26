import '../../../../core/errors/result.dart';
import '../../../groups/domain/entities/membership.dart';
import '../entities/member.dart';

abstract interface class MemberRepository {
  /// Leden van een groep, samengevoegd met hun gebruikersprofiel.
  Stream<List<Member>> watchMembers(String groupId);

  /// Voeg een bestaand gebruikersaccount (op e-mail) toe aan de groep.
  Future<Result<void>> addMemberByEmail({
    required String groupId,
    required String email,
    required MemberRole role,
  });
}
