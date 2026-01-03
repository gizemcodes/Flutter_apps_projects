class Validators {
  // Email validasyonu
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Lütfen e-posta adresinizi girin';
    }

    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Geçerli bir e-posta adresi girin';
    }

    return null;
  }

  // Şifre validasyonu
  static String? validatePassword(String? value, {int minLength = 6}) {
    if (value == null || value.isEmpty) {
      return 'Lütfen şifrenizi girin';
    }

    if (value.length < minLength) {
      return 'Şifre en az $minLength karakter olmalı';
    }

    return null;
  }

  // İsim validasyonu
  static String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Lütfen adınızı girin';
    }

    if (value.length < 2) {
      return 'İsim en az 2 karakter olmalı';
    }

    return null;
  }

  // Şifre eşleşme kontrolü
  static String? validatePasswordMatch(
    String? value,
    String? originalPassword,
  ) {
    if (value == null || value.isEmpty) {
      return 'Lütfen şifrenizi tekrar girin';
    }

    if (value != originalPassword) {
      return 'Şifreler eşleşmiyor';
    }

    return null;
  }
}
