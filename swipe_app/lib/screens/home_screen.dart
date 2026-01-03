import 'package:flutter/material.dart';
import 'package:media_module/media_module.dart';
import 'package:favorites_module/favorites_module.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final MovieService _movieService = MovieService('assets/data');
  final FavoritesService _favoritesService = FavoritesService('swipe');

  List<Movie> _movies = [];
  int _currentIndex = 0;
  bool _isLoading = true;

  Offset _cardOffset = Offset.zero;
  double _cardAngle = 0;

  @override
  void initState() {
    super.initState();
    _loadMovies();
  }

  Future<void> _loadMovies() async {
    setState(() => _isLoading = true);

    try {
      final allMovies = await _movieService.getAllMovies();

      // İzlenen, sevilen, sevmeyen, atlanan filmleri filtrele
      final unwatchedMovies = <Movie>[];

      for (var movie in allMovies) {
        final isWatched = await _movieService.isWatched(movie.id);
        final isSkipped = await _movieService.isSkipped(movie.id);
        final isDisliked = await _movieService.isDisliked(movie.id);
        final isLoved = await _favoritesService.isFavorite(movie.id, 'movie');

        if (!isWatched && !isSkipped && !isDisliked && !isLoved) {
          unwatchedMovies.add(movie);
        }
      }

      setState(() {
        _movies = unwatchedMovies;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _onPanUpdate(DragUpdateDetails details) {
    setState(() {
      _cardOffset += details.delta;
      _cardAngle = _cardOffset.dx / 1000;
    });
  }

  void _onPanEnd(DragEndDetails details) {
    final screenWidth = MediaQuery.of(context).size.width;

    if (_cardOffset.dx > screenWidth * 0.3) {
      _swipeRight(); // İZLEDİM
    } else if (_cardOffset.dx < -screenWidth * 0.3) {
      _swipeLeft(); // SONRA İZLERİM
    } else if (_cardOffset.dy > 100) {
      _swipeDown(); // SEVDİM
    } else if (_cardOffset.dy < -100) {
      _swipeUp(); // SEVMEDİM
    } else {
      _resetCard();
    }
  }

  void _resetCard() {
    setState(() {
      _cardOffset = Offset.zero;
      _cardAngle = 0;
    });
  }

  // SAĞ → İZLEDİM (nötr)
  Future<void> _swipeRight() async {
    if (_currentIndex >= _movies.length) return;

    final movie = _movies[_currentIndex];

    setState(() {
      _cardOffset = Offset(MediaQuery.of(context).size.width * 2, 0);
      _cardAngle = 0.3;
    });

    await Future.delayed(const Duration(milliseconds: 300));

    try {
      await _movieService.watchMovie(movie.id);

      setState(() {
        _currentIndex++;
        _cardOffset = Offset.zero;
        _cardAngle = 0;
      });

      if (_currentIndex >= _movies.length) {
        _showCompletionDialog();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: $e')),
        );
      }
    }
  }

  // SOL → SONRA İZLERİM (watchlist)
  Future<void> _swipeLeft() async {
    if (_currentIndex >= _movies.length) return;

    final movie = _movies[_currentIndex];

    setState(() {
      _cardOffset = Offset(-MediaQuery.of(context).size.width * 2, 0);
      _cardAngle = -0.3;
    });

    await Future.delayed(const Duration(milliseconds: 300));

    try {
      await _movieService.skipMovie(movie.id);

      setState(() {
        _currentIndex++;
        _cardOffset = Offset.zero;
        _cardAngle = 0;
      });

      if (_currentIndex >= _movies.length) {
        _showCompletionDialog();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: $e')),
        );
      }
    }
  }

  // AŞAĞI → SEVDİM (loved)
  Future<void> _swipeDown() async {
    if (_currentIndex >= _movies.length) return;

    final movie = _movies[_currentIndex];

    setState(() {
      _cardOffset = Offset(0, MediaQuery.of(context).size.height);
    });

    await Future.delayed(const Duration(milliseconds: 300));

    try {
      await _movieService.watchMovie(movie.id); // İzlendi olarak işaretle
      await _favoritesService.addFavorite(movie.id, 'movie'); // Sevdim

      setState(() {
        _currentIndex++;
        _cardOffset = Offset.zero;
        _cardAngle = 0;
      });

      if (_currentIndex >= _movies.length) {
        _showCompletionDialog();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: $e')),
        );
      }
    }
  }

  // YUKARI → SEVMEDİM (disliked)
  Future<void> _swipeUp() async {
    if (_currentIndex >= _movies.length) return;

    final movie = _movies[_currentIndex];

    setState(() {
      _cardOffset = Offset(0, -MediaQuery.of(context).size.height);
    });

    await Future.delayed(const Duration(milliseconds: 300));

    try {
      await _movieService.watchMovie(movie.id); // İzlendi olarak işaretle
      await _movieService.dislikeMovie(movie.id); // Sevmedim

      setState(() {
        _currentIndex++;
        _cardOffset = Offset.zero;
        _cardAngle = 0;
      });

      if (_currentIndex >= _movies.length) {
        _showCompletionDialog();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: $e')),
        );
      }
    }
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tüm Filmler Bitti!'),
        content: const Text('Yeni filmler için listeyi yenileyebilirsiniz.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _loadMovies();
            },
            child: const Text('Yenile'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_movies.isEmpty || _currentIndex >= _movies.length) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('SWIPE'),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.movie_outlined,
                size: 100,
                color: Colors.grey[600],
              ),
              const SizedBox(height: 20),
              Text(
                'Tüm Filmler Bitti!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Yeni filmler eklenene kadar bekleyin',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[500],
                ),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _loadMovies,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                ),
                child: const Text('Yeniden Yükle'),
              ),
            ],
          ),
        ),
      );
    }

    final movie = _movies[_currentIndex];
    final nextMovie =
        _currentIndex + 1 < _movies.length ? _movies[_currentIndex + 1] : null;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'SWIPE',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),
                  Text(
                    '${_currentIndex + 1} / ${_movies.length}',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[400],
                    ),
                  ),
                ],
              ),
            ),

            // Cards Stack
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Next card (background)
                  if (nextMovie != null)
                    Opacity(
                      opacity: 0.5,
                      child: _buildMovieCard(nextMovie, isActive: false),
                    ),

                  // Current card
                  GestureDetector(
                    onPanUpdate: _onPanUpdate,
                    onPanEnd: _onPanEnd,
                    child: Transform.translate(
                      offset: _cardOffset,
                      child: Transform.rotate(
                        angle: _cardAngle,
                        child: Stack(
                          children: [
                            _buildMovieCard(movie, isActive: true),
                            _buildSwipeOverlay(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Action Buttons
            Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildActionButton(
                    icon: Icons.watch_later_outlined,
                    color: Colors.blue,
                    label: 'SONRA',
                    onPressed: _swipeLeft,
                  ),
                  _buildActionButton(
                    icon: Icons.thumb_down,
                    color: Colors.orange,
                    label: 'SEVMEDİM',
                    onPressed: _swipeUp,
                  ),
                  _buildActionButton(
                    icon: Icons.favorite,
                    color: Colors.pink,
                    label: 'SEVDİM',
                    onPressed: _swipeDown,
                  ),
                  _buildActionButton(
                    icon: Icons.check,
                    color: Colors.green,
                    label: 'İZLEDİM',
                    onPressed: _swipeRight,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMovieCard(Movie movie, {required bool isActive}) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.85,
      height: MediaQuery.of(context).size.height * 0.65,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        boxShadow: isActive
            ? [
                BoxShadow(
                  color: Colors.red.withValues(alpha: 0.3),
                  blurRadius: 30,
                  spreadRadius: 0,
                  offset: const Offset(0, 10),
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.5),
                  blurRadius: 40,
                  spreadRadius: -5,
                  offset: const Offset(0, 20),
                ),
              ]
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 20,
                  spreadRadius: 0,
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Poster image
            Image.network(
              movie.poster,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stack) {
                return Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.grey[900]!,
                        Colors.grey[800]!,
                      ],
                    ),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.movie,
                      size: 100,
                      color: Colors.white24,
                    ),
                  ),
                );
              },
            ),

            // Gradient overlay
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.3),
                    Colors.black.withValues(alpha: 0.9),
                  ],
                  stops: const [0.4, 0.7, 1.0],
                ),
              ),
            ),

            // Movie info
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Title
                    Text(
                      movie.title,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        height: 1.2,
                        shadows: [
                          Shadow(
                            color: Colors.black,
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 12),

                    // Info chips
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        // Rating chip
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.amber.withValues(alpha: 0.5),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star,
                                color: Colors.amber,
                                size: 16,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                movie.rating.toStringAsFixed(1),
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Genre chip
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.red.withValues(alpha: 0.8),
                                Colors.red[700]!.withValues(alpha: 0.8),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.red.withValues(alpha: 0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Text(
                            movie.genre,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),

                        // Year chip
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.3),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.calendar_today,
                                color: Colors.white.withValues(alpha: 0.9),
                                size: 12,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${movie.year}',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white.withValues(alpha: 0.9),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwipeOverlay() {
    Color? overlayColor;
    String? overlayText;
    IconData? overlayIcon;
    Color? iconColor;

    if (_cardOffset.dx > 50) {
      overlayColor = Colors.green;
      overlayText = 'İZLEDİM';
      overlayIcon = Icons.check_circle;
      iconColor = Colors.green;
    } else if (_cardOffset.dx < -50) {
      overlayColor = Colors.blue;
      overlayText = 'SONRA İZLERİM';
      overlayIcon = Icons.watch_later;
      iconColor = Colors.blue;
    } else if (_cardOffset.dy > 50) {
      overlayColor = Colors.pink;
      overlayText = 'SEVDİM';
      overlayIcon = Icons.favorite;
      iconColor = Colors.pink;
    } else if (_cardOffset.dy < -50) {
      overlayColor = Colors.orange;
      overlayText = 'SEVMEDİM';
      overlayIcon = Icons.thumb_down;
      iconColor = Colors.orange;
    }

    if (overlayColor == null) return const SizedBox.shrink();

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            overlayColor.withValues(alpha: 0.4),
            overlayColor.withValues(alpha: 0.2),
          ],
        ),
        border: Border.all(
          color: overlayColor.withValues(alpha: 0.6),
          width: 3,
        ),
      ),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(30),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.3),
            shape: BoxShape.circle,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: iconColor!.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: iconColor.withValues(alpha: 0.5),
                      blurRadius: 30,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Icon(
                  overlayIcon,
                  size: 80,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.3),
                    width: 2,
                  ),
                ),
                child: Text(
                  overlayText!,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 2,
                    shadows: [
                      Shadow(
                        color: Colors.black,
                        blurRadius: 10,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required Color color,
    required String label,
    required VoidCallback onPressed,
  }) {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                color.withValues(alpha: 0.8),
                color.withValues(alpha: 0.6),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.4),
                blurRadius: 20,
                spreadRadius: 2,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onPressed,
              borderRadius: BorderRadius.circular(50),
              child: Container(
                padding: const EdgeInsets.all(16),
                child: Icon(
                  icon,
                  color: Colors.white,
                  size: 28,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: Colors.grey[300],
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}
