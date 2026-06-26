import 'package:flutter_test/flutter_test.dart';
import 'package:golfgroep/core/errors/failure.dart';
import 'package:golfgroep/core/errors/result.dart';
import 'package:golfgroep/features/auth/domain/entities/app_user.dart';
import 'package:golfgroep/features/auth/domain/repositories/auth_repository.dart';
import 'package:golfgroep/features/auth/domain/usecases/sign_in_usecase.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repo;
  late SignInUseCase useCase;

  setUp(() {
    repo = MockAuthRepository();
    useCase = SignInUseCase(repo);
  });

  test('lege/ongeldige e-mail geeft AuthFailure en roept repo niet aan', () async {
    final result = await useCase('geen-email', 'wachtwoord');

    expect(result.isSuccess, isFalse);
    expect(result.failureOrNull, isA<AuthFailure>());
    verifyNever(() => repo.signIn(any(), any()));
  });

  test('leeg wachtwoord geeft AuthFailure', () async {
    final result = await useCase('test@golf.nl', '');
    expect(result.failureOrNull, isA<AuthFailure>());
  });

  test('geldige invoer delegeert naar de repository', () async {
    final user = AppUser(
      id: 'u1',
      name: 'Tester',
      email: 'test@golf.nl',
      createdAt: DateTime(2024, 1, 1),
    );
    when(() => repo.signIn('test@golf.nl', 'geheim'))
        .thenAnswer((_) async => Success(user));

    final result = await useCase('test@golf.nl', 'geheim');

    expect(result.isSuccess, isTrue);
    expect(result.valueOrNull, equals(user));
    verify(() => repo.signIn('test@golf.nl', 'geheim')).called(1);
  });
}
