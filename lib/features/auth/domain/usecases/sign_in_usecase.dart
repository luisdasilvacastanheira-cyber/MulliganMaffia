import '../../../../core/errors/failure.dart';
import '../../../../core/errors/result.dart';
import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

/// Use case: inloggen met validatie van invoer vóór de repository-aanroep.
class SignInUseCase {
  const SignInUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<AppUser>> call(String email, String password) {
    final trimmed = email.trim();
    if (trimmed.isEmpty || !trimmed.contains('@')) {
      return Future.value(const ResultFailure(AuthFailure('Ongeldig e-mailadres.')));
    }
    if (password.isEmpty) {
      return Future.value(const ResultFailure(AuthFailure('Vul een wachtwoord in.')));
    }
    return _repository.signIn(trimmed, password);
  }
}
