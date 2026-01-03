import 'package:flutter/material.dart';
import 'package:media_module/media_module.dart';
import 'package:favorites_module/favorites_module.dart';
import 'movie_detail_screen.dart';

class WatchedMoviesScreen extends StatefulWidget {
  const WatchedMoviesScreen({super.key});

  @override
  State<WatchedMoviesScreen> createState() => _WatchedMoviesScreenState();
}

class _WatchedMoviesScreenState extends State<WatchedMoviesScreen> {
  final MovieService _movieService = MovieService('assets/data');
  final FavoritesService _favoritesService = FavoritesService('swipe');

  List<Movie> _watchedMovies = [];
  Map<int, bool> _lovedStatus = {};
  Map<int, bool> _dislikedStatus = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadWatchedMovies();
  }

  Future<void> _loadWatchedMovies() async {
    setState(() => _isLoading = true);

    try {
      final allMovies = await _movieService.getAllMovies();
      final watchedIds = await _movieService.getWatchedMovieIds();

      // Sevilen ve sevmeyen durumlarını al
      final lovedStatus = <int, bool>{};
      final dislikedStatus = <int, bool>{};

      for (var id in watchedIds) {
        lovedStatus[id] = await _favoritesService.isFavorite(id, 'movie');
        dislikedStatus[id] = await _movieService.isDisliked(id);
      }

      final watched =
          allMovies.where((movie) => watchedIds.contains(movie.id)).toList();

      setState(() {
        _watchedMovies = watched;
        _lovedStatus = lovedStatus;
        _dislikedStatus = dislikedStatus;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  String _getStatus(Movie movie) {
    if (_lovedStatus[movie.id] == true) return 'Sevdim';
    if (_dislikedStatus[movie.id] == true) return 'Sevmedim';
    return 'İzledim';
  }

  Color _getStatusColor(Movie movie) {
    if (_lovedStatus[movie.id] == true) return Colors.pink;
    if (_dislikedStatus[movie.id] == true) return Colors.orange;
    return Colors.green;
  }

  IconData _getStatusIcon(Movie movie) {
    if (_lovedStatus[movie.id] == true) return Icons.favorite;
    if (_dislikedStatus[movie.id] == true) return Icons.thumb_down;
    return Icons.check;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'İzlediklerim',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _watchedMovies.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.movie_outlined,
                        size: 80,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Henüz film izlemediniz',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Filmleri kaydırarak işaretleyin!',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadWatchedMovies,
                  child: GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 0.65,
                    ),
                    itemCount: _watchedMovies.length,
                    itemBuilder: (context, index) {
                      final movie = _watchedMovies[index];
                      final status = _getStatus(movie);
                      final statusColor = _getStatusColor(movie);
                      final statusIcon = _getStatusIcon(movie);

                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    MovieDetailScreen(movie: movie),
                              ),
                            ).then((_) => _loadWatchedMovies());
                          },
                          child: Stack(
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Container(
                                      width: double.infinity,
                                      color: Colors.grey[800],
                                      child: Image.network(
                                        movie.poster,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stack) {
                                          return const Center(
                                            child: Icon(
                                              Icons.movie,
                                              size: 60,
                                              color: Colors.white54,
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(8),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          movie.title,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.star,
                                              size: 14,
                                              color: Colors.amber,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              movie.rating.toStringAsFixed(1),
                                              style:
                                                  const TextStyle(fontSize: 12),
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              movie.genre,
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: Colors.grey[400],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              Positioned(
                                top: 8,
                                right: 8,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: statusColor.withValues(alpha: 0.9),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        statusIcon,
                                        size: 12,
                                        color: Colors.white,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        status,
                                        style: const TextStyle(
                                          fontSize: 10,
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
