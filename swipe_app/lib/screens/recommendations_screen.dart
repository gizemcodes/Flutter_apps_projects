import 'package:flutter/material.dart';
import 'package:media_module/media_module.dart';
import 'package:recommendation_module/recommendation_module.dart';
import 'package:favorites_module/favorites_module.dart';
import 'package:core_module/core_module.dart';
import 'movie_detail_screen.dart';

class RecommendationsScreen extends StatefulWidget {
  const RecommendationsScreen({super.key});

  @override
  State<RecommendationsScreen> createState() => _RecommendationsScreenState();
}

class _RecommendationsScreenState extends State<RecommendationsScreen> {
  final MovieService _movieService = MovieService('assets/data');
  final RecommendationService _recommendationService =
      RecommendationService('swipe');
  final FavoritesService _favoritesService = FavoritesService('swipe');
  final SessionManager _sessionManager = SessionManager('swipe');

  List<Movie> _recommendedMovies = [];
  bool _isLoading = true;
  bool _isGenerating = false;

  @override
  void initState() {
    super.initState();
    _loadRecommendations();
  }

  Future<void> _loadRecommendations() async {
    setState(() => _isLoading = true);

    try {
      final user = await _sessionManager.getUser();
      if (user == null) {
        setState(() => _isLoading = false);
        return;
      }

      // Öneri ID'lerini al
      final recommendedIds =
          await _recommendationService.getRecommendedItemIds(user.id);

      if (recommendedIds.isEmpty) {
        setState(() {
          _recommendedMovies = [];
          _isLoading = false;
        });
        return;
      }

      // Filmleri al
      final allMovies = await _movieService.getAllMovies();
      final recommended = allMovies
          .where((movie) => recommendedIds.contains(movie.id))
          .toList();

      setState(() {
        _recommendedMovies = recommended;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _generateRecommendations() async {
    setState(() => _isGenerating = true);

    try {
      final user = await _sessionManager.getUser();
      if (user == null) {
        throw Exception('Lütfen giriş yapın');
      }

      // İzlenen + Sevilen filmleri al
      final watchedMovies = await _movieService.getWatchedMovies();
      final lovedIds = await _favoritesService.getFavoriteIds('movie');
      final dislikedMovies = await _movieService.getDislikedMovies();

      final allWatchedIds = <int>{
        ...watchedMovies.map((m) => m.id),
        ...lovedIds,
        ...dislikedMovies.map((m) => m.id),
      }.toList();

      if (allWatchedIds.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Öneri oluşturmak için en az 1 film izleyin!'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        setState(() => _isGenerating = false);
        return;
      }

      // Tüm filmleri al
      final allMovies = await _movieService.getAllMovies();

      // Film verilerini map formatına çevir
      final moviesData = allMovies
          .map((m) => {
                'id': m.id,
                'genre': m.genre,
                'rating': m.rating,
                'year': m.year,
              })
          .toList();

      // Önerileri oluştur
      await _recommendationService.generateRecommendations(
        userId: user.id,
        likedItemIds: allWatchedIds,
        allItems: moviesData,
        itemType: 'movie',
        maxRecommendations: 10,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Öneriler oluşturuldu!'),
            backgroundColor: Colors.green,
          ),
        );
      }

      _loadRecommendations();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Hata: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isGenerating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Öneriler',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: _isGenerating
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Icon(Icons.refresh),
            onPressed: _isGenerating ? null : _generateRecommendations,
            tooltip: 'Önerileri Yenile',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _recommendedMovies.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.lightbulb_outline,
                        size: 80,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Henüz öneri yok',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Film izleyerek öneriler oluşturun!',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[500],
                        ),
                      ),
                      const SizedBox(height: 30),
                      ElevatedButton.icon(
                        onPressed: _generateRecommendations,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                        ),
                        icon: const Icon(Icons.auto_awesome),
                        label: const Text('Öneri Oluştur'),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadRecommendations,
                  child: GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 0.65,
                    ),
                    itemCount: _recommendedMovies.length,
                    itemBuilder: (context, index) {
                      final movie = _recommendedMovies[index];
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
                            ).then((_) => _loadRecommendations());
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
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: Colors.red.withValues(alpha: 0.9),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.auto_awesome,
                                    color: Colors.white,
                                    size: 16,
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
