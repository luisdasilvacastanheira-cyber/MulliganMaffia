import '../../../../core/errors/failure.dart';
import '../../../../core/errors/result.dart';
import '../repositories/auth_repository.dart';

class ResetPasswordUseCase {
  const ResetPasswordUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<void>> call(String email) {
    final trimmed = email.trim();
    if (trimmed.isEmpty || !trimmed.contains('@')) {
      return Future.value(const ResultFailure(AuthFailure('Ongeldig e-mailadres.')));
    }
    return _repository.resetPassword(trimmed);
  }
}
