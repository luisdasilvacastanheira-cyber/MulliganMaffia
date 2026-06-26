import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/errors/result.dart';
import '../../../../services/auth_service.dart';
import '../../../../services/firestore_service.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthService authService,
    required FirestoreService firestore,
  })  : _auth = authService,
        _fs = firestore;

  final AuthService _auth;
  final FirestoreService _fs;

  @override
  Stream<AppUser?> watchCurrentUser() {
    return _auth.authStateChanges().asyncExpand((user) {
      if (user == null) return Stream<AppUser?>.value(null);
      // Live profiel uit Firestore; valt terug op auth-gegevens als doc ontbreekt.
      return _fs.users.doc(user.uid).snapshots().map((snap) {
        if (snap.exists && snap.data() != null) {
          return AppUser.fromMap(snap.id, snap.data()!);
        }
        return AppUser(
          id: user.uid,
          name: user.displayName ?? user.email ?? '',
          email: user.email ?? '',
          createdAt: DateTime.now(),
        );
      });
    });
  }

  @override
  Future<Result<AppUser>> signIn(String email, String password) async {
    try {
      final cred = await _auth.signIn(email, password);
      final uid = cred.user!.uid;
      final snap = await _fs.users.doc(uid).get();
      final user = snap.exists
          ? AppUser.fromMap(snap.id, snap.data()!)
          : AppUser(id: uid, name: email, email: email, createdAt: DateTime.now());

      // Maak profiel aan als het nog niet bestaat.
      if (!snap.exists) {
        await _fs.users.doc(uid).set(user.toMap());
      }
      return Success(user);
    } on FirebaseAuthException catch (e) {
      return ResultFailure(AuthFailure(_mapAuthError(e.code)));
    } catch (_) {
      return const ResultFailure(UnknownFailure());
    }
  }

  @override
  Future<Result<void>> resetPassword(String email) async {
    try {
      await _auth.resetPassword(email);
      return const Success(null);
    } on FirebaseAuthException catch (e) {
      return ResultFailure(AuthFailure(_mapAuthError(e.code)));
    } catch (_) {
      return const ResultFailure(UnknownFailure());
    }
  }

  @override
  Future<Result<void>> signOut() async {
    try {
      await _auth.signOut();
      return const Success(null);
    } catch (_) {
      return const ResultFailure(UnknownFailure());
    }
  }

  @override
  Future<Result<void>> setLastSelectedGroup(String userId, String groupId) async {
    try {
      await _fs.users.doc(userId).set(
        {'lastSelectedGroupId': groupId},
        SetOptions(merge: true),
      );
      return const Success(null);
    } catch (_) {
      return const ResultFailure(UnknownFailure());
    }
  }

  String _mapAuthError(String code) => switch (code) {
        'invalid-email' => 'Ongeldig e-mailadres.',
        'user-disabled' => 'Dit account is uitgeschakeld.',
        'user-not-found' ||
        'wrong-password' ||
        'invalid-credential' =>
          'Onjuiste e-mail of wachtwoord.',
        'too-many-requests' => 'Te veel pogingen. Probeer het later opnieuw.',
        _ => 'Inloggen mislukt. Probeer het opnieuw.',
      };
}
