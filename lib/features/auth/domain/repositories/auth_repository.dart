import '../../../../core/errors/result.dart';
import '../entities/app_user.dart';

abstract interface class AuthRepository {
  /// Emit het ingelogde profiel (of null bij uitloggen).
  Stream<AppUser?> watchCurrentUser();

  Future<Result<AppUser>> signIn(String email, String password);

  Future<Result<void>> resetPassword(String email);

  Future<Result<void>> signOut();

  /// Sla de laatst geselecteerde groep op bij het gebruikersprofiel.
  Future<Result<void>> setLastSelectedGroup(String userId, String groupId);
}
