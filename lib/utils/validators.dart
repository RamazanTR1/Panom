/// Tasarım prototipindeki doğrulama kuralları ve mesajları.
abstract final class Validators {
  static final _email = RegExp(r'^\S+@\S+\.\S+$');

  static String? email(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'E-posta adresi gerekli.';
    if (!_email.hasMatch(v)) return 'Geçerli bir e-posta adresi girin.';
    return null;
  }

  static String? loginPassword(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Şifre gerekli.';
    if (v.length < 6) return 'Şifre en az 6 karakter olmalı.';
    return null;
  }

  static String? newPassword(String? value) =>
      (value ?? '').length < 8 ? 'Şifre en az 8 karakter olmalı.' : null;

  static String? name(String? value) =>
      (value ?? '').trim().isEmpty ? 'Ad soyad gerekli.' : null;

  static String? title(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'İlan başlığı gerekli.';
    if (v.length < 5) return 'Başlık en az 5 karakter olmalı.';
    return null;
  }

  static String? description(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Açıklama gerekli.';
    if (v.length < 20) return 'Açıklama en az 20 karakter olmalı.';
    return null;
  }

  /// 1 (zayıf) – 4 (güçlü).
  static int passwordScore(String password) {
    var score = 0;
    if (password.length >= 8) score++;
    if (RegExp('[A-ZÇĞİÖŞÜ]').hasMatch(password)) score++;
    if (RegExp(r'\d').hasMatch(password)) score++;
    if (RegExp('[^A-Za-z0-9ÇĞİÖŞÜçğıöşü]').hasMatch(password)) score++;
    return score < 1 ? 1 : score;
  }
}
