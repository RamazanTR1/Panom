import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/ad.dart';

/// Kullanıcıya gösterilecek Türkçe mesaj taşıyan hata.
class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract class AuthService {
  Stream<AppUser?> get userChanges;
  AppUser? get currentUser;

  Future<void> signIn(String email, String password);
  Future<void> register(String name, String email, String password);
  Future<void> sendPasswordReset(String email);
  Future<void> changePassword(String current, String next);
  Future<void> signOut();
}

class FirebaseAuthService implements AuthService {
  FirebaseAuthService(this._auth, this._db);

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  AppUser? _map(User? user) {
    if (user == null) return null;
    final email = user.email ?? '';
    final name = user.displayName;
    return AppUser(
      id: user.uid,
      name: name == null || name.isEmpty ? email.split('@').first : name,
      email: email,
      memberSince: user.metadata.creationTime,
    );
  }

  @override
  Stream<AppUser?> get userChanges => _auth.userChanges().map(_map);

  @override
  AppUser? get currentUser => _map(_auth.currentUser);

  @override
  Future<void> signIn(String email, String password) => _guard(() async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  });

  @override
  Future<void> register(String name, String email, String password) =>
      _guard(() async {
        final credential = await _auth.createUserWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
        final user = credential.user!;
        await user.updateDisplayName(name.trim());
        // E-posta bilerek yazılmıyor: bu belgeyi tüm üyeler okuyabilir.
        await _db.collection('users').doc(user.uid).set({
          'name': name.trim(),
          'createdAt': FieldValue.serverTimestamp(),
        });
        await user.reload();
      });

  @override
  Future<void> sendPasswordReset(String email) =>
      _guard(() => _auth.sendPasswordResetEmail(email: email.trim()));

  @override
  Future<void> changePassword(String current, String next) => _guard(() async {
    final user = _auth.currentUser!;
    await user.reauthenticateWithCredential(
      EmailAuthProvider.credential(email: user.email!, password: current),
    );
    await user.updatePassword(next);
  });

  @override
  Future<void> signOut() => _auth.signOut();

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } on FirebaseAuthException catch (e) {
      throw AppException(authErrorMessage(e.code));
    } on FirebaseException {
      throw const AppException('Sunucuya ulaşılamadı. Tekrar deneyin.');
    }
  }
}

String authErrorMessage(String code) => switch (code) {
  'invalid-credential' ||
  'wrong-password' ||
  'user-not-found' => 'E-posta veya şifre hatalı.',
  'email-already-in-use' => 'Bu e-posta adresi zaten kayıtlı.',
  'weak-password' => 'Daha güçlü bir şifre seçin.',
  'invalid-email' => 'Geçerli bir e-posta adresi girin.',
  'user-disabled' => 'Bu hesap devre dışı bırakılmış.',
  'too-many-requests' => 'Çok fazla deneme. Biraz sonra tekrar deneyin.',
  'network-request-failed' => 'İnternet bağlantınızı kontrol edin.',
  'operation-not-allowed' =>
    'E-posta ile giriş Firebase projesinde etkin değil.',
  _ => 'İşlem tamamlanamadı. Tekrar deneyin.',
};
