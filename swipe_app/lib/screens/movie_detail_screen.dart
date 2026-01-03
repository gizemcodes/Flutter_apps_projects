import 'package:flutter/material.dart';
import 'package:media_module/media_module.dart';
import 'package:rating_module/rating_module.dart';
import 'package:core_module/core_module.dart';

class MovieDetailScreen extends StatefulWidget {
  final Movie movie;

  const MovieDetailScreen({
    super.key,
    required this.movie,
  });

  @override
  State<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen> {
  final RatingService _ratingService = RatingService('swipe');
  final SessionManager _sessionManager = SessionManager('swipe');

  Rating? _userRating;
  double _averageRating = 0.0;
  int _ratingCount = 0;
  Map<int, int> _distribution = {};

  @override
  void initState() {
    super.initState();
    _loadRatings();
  }

  Future<void> _loadRatings() async {
    final user = await _sessionManager.getUser();
    if (user == null) return;

    final userRating = await _ratingService.getUserRating(
      widget.movie.id,
      'movie',
      user.id,
    );

    final average = await _ratingService.getAverageRating(
      widget.movie.id,
      'movie',
    );

    final count = await _ratingService.getRatingCount(
      widget.movie.id,
      'movie',
    );

    final dist = await _ratingService.getRatingDistribution(
      widget.movie.id,
      'movie',
    );

    setState(() {
      _userRating = userRating;
      _averageRating = average;
      _ratingCount = count;
      _distribution = dist;
    });
  }

  Future<void> _showRatingDialog() async {
    final user = await _sessionManager.getUser();
    if (user == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Lütfen giriş yapın')),
        );
      }
      return;
    }

    int selectedScore = _userRating?.score ?? 5;
    final reviewController =
        TextEditingController(text: _userRating?.review ?? '');

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Filmi Puanla'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.movie.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    return IconButton(
                      icon: Icon(
                        index < selectedScore ? Icons.star : Icons.star_border,
                        size: 40,
                        color: Colors.amber,
                      ),
                      onPressed: () {
                        setDialogState(() {
                          selectedScore = index + 1;
                        });
                      },
                    );
                  }),
                ),
                Text(
                  '$selectedScore / 5',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: reviewController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Yorumunuz (İsteğe Bağlı)',
                    border: OutlineInputBorder(),
                    hintText: 'Bu film hakkında düşünceleriniz...',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            if (_userRating != null)
              TextButton(
                onPressed: () async {
                  await _ratingService.deleteRating(
                    widget.movie.id,
                    'movie',
                    user.id,
                  );
                  if (mounted) {
                    Navigator.pop(context, {'deleted': true});
                  }
                },
                child: const Text(
                  'Puanı Sil',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('İptal'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, {
                  'score': selectedScore,
                  'review': reviewController.text.trim(),
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              child: const Text('Kaydet'),
            ),
          ],
        ),
      ),
    );

    if (result != null) {
      if (result['deleted'] == true) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Puanınız silindi'),
              backgroundColor: Colors.red,
            ),
          );
        }
        _loadRatings();
        return;
      }

      try {
        await _ratingService.addOrUpdateRating(
          itemId: widget.movie.id,
          itemType: 'movie',
          userId: user.id,
          score: result['score'],
          review: result['review'].isEmpty ? null : result['review'],
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Puanınız kaydedildi'),
              backgroundColor: Colors.green,
            ),
          );
        }

        _loadRatings();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Hata: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 400,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Image.network(
                widget.movie.poster,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stack) {
                  return Container(
                    color: Colors.grey[800],
                    child: const Center(
                      child: Icon(Icons.movie, size: 80, color: Colors.white54),
                    ),
                  );
                },
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.movie.title,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 24),
                      const SizedBox(width: 8),
                      Text(
                        _averageRating > 0
                            ? _averageRating.toStringAsFixed(1)
                            : widget.movie.rating.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        ' / 5',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[400],
                        ),
                      ),
                      if (_ratingCount > 0) ...[
                        const SizedBox(width: 8),
                        Text(
                          '($_ratingCount değerlendirme)',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[400],
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 16),
                      const SizedBox(width: 4),
                      Text('${widget.movie.year}'),
                      const SizedBox(width: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          widget.movie.genre,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  if (_userRating != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.green.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.green),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle, color: Colors.green),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Puanınız: ${_userRating!.score} ⭐',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                if (_userRating!.review != null)
                                  Text(
                                    _userRating!.review!,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[300],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: _showRatingDialog,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ] else ...[
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _showRatingDialog,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        icon: const Icon(Icons.star),
                        label: const Text(
                          'Bu Filmi Puanla',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (_distribution.isNotEmpty) ...[
                    const Text(
                      'Puan Dağılımı',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...List.generate(5, (index) {
                      final star = 5 - index;
                      final count = _distribution[star] ?? 0;
                      final percentage =
                          _ratingCount > 0 ? (count / _ratingCount * 100) : 0.0;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Text('$star ⭐'),
                            const SizedBox(width: 8),
                            Expanded(
                              child: LinearProgressIndicator(
                                value: percentage / 100,
                                backgroundColor: Colors.grey[800],
                                valueColor:
                                    const AlwaysStoppedAnimation(Colors.amber),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '$count',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[400],
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 24),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
