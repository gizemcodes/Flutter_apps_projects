import 'package:flutter/material.dart';
import 'package:core_module/core_module.dart';
import 'package:media_module/media_module.dart';
import 'package:favorites_module/favorites_module.dart';
import 'auth/login_screen.dart';
import 'watchlist_screen.dart';
import 'disliked_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final SessionManager _sessionManager = SessionManager('swipe');
  final AuthService _authService = AuthService(
    storageService: StorageService('assets/data'),
    sessionManager: SessionManager('swipe'),
  );
  final MovieService _movieService = MovieService('assets/data');
  final FavoritesService _favoritesService = FavoritesService('swipe');

  User? _currentUser;
  bool _isLoading = true;
  int _watchedCount = 0;
  int _lovedCount = 0;
  int _watchlistCount = 0;
  int _dislikedCount = 0;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = await _sessionManager.getUser();

    // İstatistikleri al
    final watchedIds = await _movieService.getWatchedMovieIds();
    final lovedIds = await _favoritesService.getFavoriteIds('movie');
    final watchlistMovies = await _movieService.getSkippedMovies();
    final dislikedMovies = await _movieService.getDislikedMovies();

    setState(() {
      _currentUser = user;
      _watchedCount =
          watchedIds.length + lovedIds.length + dislikedMovies.length;
      _lovedCount = lovedIds.length;
      _watchlistCount = watchlistMovies.length;
      _dislikedCount = dislikedMovies.length;
      _isLoading = false;
    });
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Çıkış Yap'),
        content: const Text('Çıkış yapmak istediğinizden emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('İptal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Çıkış Yap',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await _authService.logout();

      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (_) => const LoginScreen(),
          ),
          (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Profil',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const SizedBox(height: 20),
            // Avatar
            CircleAvatar(
              radius: 60,
              backgroundColor: Colors.red,
              child: Text(
                _currentUser?.name.substring(0, 1).toUpperCase() ?? 'K',
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 20),
            // İsim
            Text(
              _currentUser?.name ?? 'Kullanıcı',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _currentUser?.email ?? 'email@example.com',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[400],
              ),
            ),
            const SizedBox(height: 30),
            // İstatistikler
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildStatCard('İzlenen', '$_watchedCount'),
                _buildStatCard('Sevilen', '$_lovedCount'),
                _buildStatCard('Listede', '$_watchlistCount'),
              ],
            ),
            const SizedBox(height: 30),
            // Menü öğeleri
            _buildMenuItem(
              icon: Icons.watch_later_outlined,
              title: 'İzleyeceğim',
              badge: _watchlistCount > 0 ? '$_watchlistCount' : null,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const WatchlistScreen(),
                  ),
                ).then((_) => _loadUser());
              },
            ),
            _buildMenuItem(
              icon: Icons.thumb_down_outlined,
              title: 'Sevmediklerim',
              badge: _dislikedCount > 0 ? '$_dislikedCount' : null,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const DislikedScreen(),
                  ),
                ).then((_) => _loadUser());
              },
            ),
            _buildMenuItem(
              icon: Icons.person_outline,
              title: 'Profili Düzenle',
              onTap: () {},
            ),
            _buildMenuItem(
              icon: Icons.notifications_outlined,
              title: 'Bildirimler',
              onTap: () {},
            ),
            _buildMenuItem(
              icon: Icons.settings_outlined,
              title: 'Ayarlar',
              onTap: () {},
            ),
            _buildMenuItem(
              icon: Icons.help_outline,
              title: 'Yardım',
              onTap: () {},
            ),
            const SizedBox(height: 20),
            // Çıkış yap butonu
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: _logout,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: const BorderSide(color: Colors.red),
                ),
                child: const Text(
                  'Çıkış Yap',
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[400],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    String? badge,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon),
        title: Row(
          children: [
            Text(title),
            if (badge != null) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  badge,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
