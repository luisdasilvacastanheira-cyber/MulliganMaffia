import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/usecases/reset_password_usecase.dart';
import '../../domain/usecases/sign_in_usecase.dart';
import '../../domain/usecases/sign_out_usecase.dart';

// ---------- Use cases ----------
final signInUseCaseProvider =
    Provider((ref) => SignInUseCase(ref.watch(authRepositoryProvider)));
final signOutUseCaseProvider =
    Provider((ref) => SignOutUseCase(ref.watch(authRepositoryProvider)));
final resetPasswordUseCaseProvider =
    Provider((ref) => ResetPasswordUseCase(ref.watch(authRepositoryProvider)));

/// Live ingelogde gebruiker (null = uitgelogd).
final currentUserProvider = StreamProvider<AppUser?>(
    (ref) => ref.watch(authRepositoryProvider).watchCurrentUser());

/// Controller voor login-acties. Houdt loading/foutstatus bij.
class AuthController extends AutoDisposeAsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<bool> signIn(String email, String password) async {
    state = const AsyncLoading();
    final result = await ref.read(signInUseCaseProvider).call(email, password);
    return result.when(
      success: (_) {
        state = const AsyncData(null);
        return true;
      },
      failure: (f) {
        state = AsyncError(f, StackTrace.current);
        return false;
      },
    );
  }

  Future<Failure?> resetPassword(String email) async {
    final result = await ref.read(resetPasswordUseCaseProvider).call(email);
    return result.failureOrNull;
  }

  Future<void> signOut() async {
    await ref.read(signOutUseCaseProvider).call();
  }
}

final authControllerProvider =
    AutoDisposeAsyncNotifierProvider<AuthController, void>(AuthController.new);
