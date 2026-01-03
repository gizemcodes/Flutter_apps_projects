class AppConstants {
  // Hata mesajları
  static const String emailAlreadyExists =
      'Bu e-posta adresi zaten kullanılıyor';
  static const String invalidCredentials = 'E-posta veya şifre hatalı';
  static const String networkError = 'Bağlantı hatası. Lütfen tekrar deneyin.';

  // Başarı mesajları
  static const String loginSuccess = 'Giriş başarılı';
  static const String registerSuccess = 'Kayıt başarılı';
  static const String logoutSuccess = 'Çıkış yapıldı';

  // Validasyon limitleri
  static const int minPasswordLength = 6;
  static const int minNameLength = 2;
}
