import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/user.dart';

class SessionManager {
  static const String _keyIsLoggedIn = 'is_logged_in';
  static const String _keyUserId = 'user_id';
  static const String _keyUserData = 'user_data';

  final String appName;

  SessionManager(this.appName);

  // Oturum aç
  Future<void> saveSession(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('${appName}_$_keyIsLoggedIn', true);
    await prefs.setInt('${appName}_$_keyUserId', user.id);
    await prefs.setString(
      '${appName}_$_keyUserData',
      jsonEncode(user.toJson()),
    );
  }

  // Oturum kapat
  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('${appName}_$_keyIsLoggedIn');
    await prefs.remove('${appName}_$_keyUserId');
    await prefs.remove('${appName}_$_keyUserData');
  }

  // Oturum kontrolü
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('${appName}_$_keyIsLoggedIn') ?? false;
  }

  // Kullanıcı ID'sini al
  Future<int?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('${appName}_$_keyUserId');
  }

  // Kullanıcı verisini al
  Future<User?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userData = prefs.getString('${appName}_$_keyUserData');

    if (userData == null) return null;

    try {
      return User.fromJson(jsonDecode(userData));
    } catch (e) {
      return null;
    }
  }
}
