import '../models/user.dart';
import 'storage_service.dart';
import 'session_manager.dart';

class AuthService {
  final StorageService storageService;
  final SessionManager sessionManager;
  User? currentUser;

  AuthService({required this.storageService, required this.sessionManager});

  // Oturum başlat (uygulama açılışında)
  Future<User?> initializeAuth() async {
    final isLoggedIn = await sessionManager.isLoggedIn();
    if (isLoggedIn) {
      currentUser = await sessionManager.getUser();
      return currentUser;
    }
    return null;
  }

  // Kullanıcı kaydı
  Future<User> register(String email, String password, String name) async {
    final users = await _getUsers();

    // Email kontrolü (case-insensitive)
    if (users.any((u) => u.email.toLowerCase() == email.toLowerCase())) {
      throw Exception('Bu e-posta adresi zaten kullanılıyor');
    }

    // Yeni ID oluştur
    int newId = 1;
    if (users.isNotEmpty) {
      newId = users.map((u) => u.id).reduce((a, b) => a > b ? a : b) + 1;
    }

    // Yeni kullanıcı
    final newUser = User(
      id: newId,
      email: email.toLowerCase(),
      password: password,
      name: name,
      createdAt: DateTime.now(),
    );

    users.add(newUser);
    await _saveUsers(users);

    // Oturum aç
    await sessionManager.saveSession(newUser);
    currentUser = newUser;

    return newUser;
  }

  // Giriş yap
  Future<User> login(String email, String password) async {
    final users = await _getUsers();

    try {
      final user = users.firstWhere(
        (u) =>
            u.email.toLowerCase() == email.toLowerCase() &&
            u.password == password,
      );

      // Oturum aç
      await sessionManager.saveSession(user);
      currentUser = user;

      return user;
    } catch (e) {
      throw Exception('E-posta veya şifre hatalı');
    }
  }

  // Çıkış yap
  Future<void> logout() async {
    await sessionManager.clearSession();
    currentUser = null;
  }

  // Kullanıcıları oku
  Future<List<User>> _getUsers() async {
    try {
      final data = await storageService.readJsonFile('users.json');
      return data.map((json) => User.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  // Kullanıcıları kaydet
  Future<void> _saveUsers(List<User> users) async {
    final data = users.map((u) => u.toJson()).toList();
    await storageService.writeJsonFile('users.json', data);
  }
}
