import 'package:flutter/material.dart';
import 'package:core_module/core_module.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  final Widget homeScreen;

  const SplashScreen({
    super.key,
    required this.homeScreen,
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final AuthService _authService = AuthService(
    storageService: StorageService('assets/data'),
    sessionManager: SessionManager('nbr'),
  );

  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    // 2 saniye splash animasyonu
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    // Oturum kontrolü
    final user = await _authService.initializeAuth();

    if (!mounted) return;

    if (user != null) {
      // Giriş yapılmış, ana ekrana git
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => widget.homeScreen),
      );
    } else {
      // Giriş yapılmamış, login ekranına git
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.purple,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // App ikonu
            const Icon(
              Icons.confirmation_number,
              size: 100,
              color: Colors.white,
            ),
            const SizedBox(height: 20),
            // App ismi
            const Text(
              'NBR?',
              style: TextStyle(
                color: Colors.white,
                fontSize: 48,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Etkinlik Bileti',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.8),
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 40),
            // Loading
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
