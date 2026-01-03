import 'package:flutter/material.dart';
import 'package:marketplace_module/marketplace_module.dart';
import 'package:favorites_module/favorites_module.dart';
import 'package:offer_module/offer_module.dart';
import 'package:rating_module/rating_module.dart';
import 'package:core_module/core_module.dart';

class ItemDetailScreen extends StatefulWidget {
  final Item item;

  const ItemDetailScreen({
    super.key,
    required this.item,
  });

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  final FavoritesService _favoritesService = FavoritesService('rebit');
  final OfferService _offerService = OfferService('rebit');
  final RatingService _ratingService = RatingService('rebit');
  final SessionManager _sessionManager = SessionManager('rebit');

  bool _isFavorite = false;

  Rating? _userRating;
  double _averageRating = 0.0;
  int _ratingCount = 0;

  @override
  void initState() {
    super.initState();
    _checkFavorite();
    _loadSellerRating();
  }

  Future<void> _checkFavorite() async {
    final isFav = await _favoritesService.isFavorite(widget.item.id, 'item');
    setState(() {
      _isFavorite = isFav;
    });
  }

  Future<void> _loadSellerRating() async {
    final user = await _sessionManager.getUser();
    if (user == null) return;

    // Satıcı ID'si olarak demo amaçlı 1 kullanıyoruz
    // Gerçek uygulamada item.sellerId olmalı
    final sellerId = 1;

    final userRating = await _ratingService.getUserRating(
      sellerId,
      'seller',
      user.id,
    );

    final average = await _ratingService.getAverageRating(
      sellerId,
      'seller',
    );

    final count = await _ratingService.getRatingCount(
      sellerId,
      'seller',
    );

    setState(() {
      _userRating = userRating;
      _averageRating = average;
      _ratingCount = count;
    });
  }

  Future<void> _toggleFavorite() async {
    if (_isFavorite) {
      await _favoritesService.removeFavorite(widget.item.id, 'item');
    } else {
      await _favoritesService.addFavorite(widget.item.id, 'item');
    }

    setState(() {
      _isFavorite = !_isFavorite;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              _isFavorite ? 'Favorilere eklendi' : 'Favorilerden çıkarıldı'),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  Future<void> _showSellerRatingDialog() async {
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
          title: const Text('Satıcıyı Puanla'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Bu satıcıyla yaptığınız alışverişi değerlendirin',
                  style: TextStyle(
                    fontSize: 14,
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
                        color: Colors.orange,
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
                    hintText: 'Satıcı hakkında düşünceleriniz...',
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
                    1, // sellerId
                    'seller',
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
                backgroundColor: Colors.orange,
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
        _loadSellerRating();
        return;
      }

      try {
        await _ratingService.addOrUpdateRating(
          itemId: 1, // sellerId
          itemType: 'seller',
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

        _loadSellerRating();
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

  Future<void> _makeOffer() async {
    final user = await _sessionManager.getUser();
    if (user == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Lütfen giriş yapın')),
        );
      }
      return;
    }

    final offerController = TextEditingController(
      text: (widget.item.price * 0.8).toStringAsFixed(0),
    );
    final messageController = TextEditingController();

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Teklif Ver'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.item.title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Satıcının Fiyatı: ₺${widget.item.price.toStringAsFixed(0)}',
                style: TextStyle(color: Colors.grey[400]),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: offerController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Teklif Fiyatı (₺)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.attach_money),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: messageController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Mesaj (İsteğe Bağlı)',
                  border: OutlineInputBorder(),
                  hintText: 'Teklifiniz hakkında bir not ekleyin...',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () {
              final price = double.tryParse(offerController.text);
              if (price != null && price > 0 && price < widget.item.price) {
                Navigator.pop(context, {
                  'price': price,
                  'message': messageController.text.trim(),
                });
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Teklif orijinal fiyattan düşük olmalı!'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
            ),
            child: const Text('Gönder'),
          ),
        ],
      ),
    );

    if (result != null) {
      try {
        await _offerService.makeOffer(
          itemId: widget.item.id,
          buyerId: user.id,
          sellerId: 1,
          originalPrice: widget.item.price,
          offeredPrice: result['price'],
          message: result['message'].isEmpty ? null : result['message'],
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Teklifiniz gönderildi!'),
              backgroundColor: Colors.green,
            ),
          );
        }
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
            expandedHeight: 300,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: widget.item.images.isNotEmpty
                  ? Image.network(
                      widget.item.images[0],
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stack) {
                        return Container(
                          color: Colors.grey[800],
                          child: const Center(
                            child: Icon(
                              Icons.broken_image,
                              size: 80,
                              color: Colors.white54,
                            ),
                          ),
                        );
                      },
                    )
                  : Container(
                      color: Colors.grey[800],
                      child: const Center(
                        child: Icon(
                          Icons.image,
                          size: 80,
                          color: Colors.white54,
                        ),
                      ),
                    ),
            ),
            actions: [
              IconButton(
                icon: Icon(
                  _isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: _isFavorite ? Colors.orange : Colors.white,
                ),
                onPressed: _toggleFavorite,
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.orange.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          widget.item.category,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          widget.item.condition,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.item.title,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '₺${widget.item.price.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(Icons.location_on, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        widget.item.location,
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.access_time, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        DateFormatter.toRelativeTime(widget.item.createdAt),
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[400],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[900],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Satıcı Değerlendirmesi',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (_ratingCount > 0)
                              Text(
                                '($_ratingCount)',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[400],
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Icon(Icons.star,
                                color: Colors.orange, size: 24),
                            const SizedBox(width: 8),
                            Text(
                              _averageRating > 0
                                  ? _averageRating.toStringAsFixed(1)
                                  : '0.0',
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
                          ],
                        ),
                        const SizedBox(height: 12),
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
                                const Icon(Icons.check_circle,
                                    color: Colors.green, size: 20),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Puanınız: ${_userRating!.score} ⭐',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                      if (_userRating!.review != null)
                                        Text(
                                          _userRating!.review!,
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: Colors.grey[300],
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.edit, size: 18),
                                  onPressed: _showSellerRatingDialog,
                                ),
                              ],
                            ),
                          ),
                        ] else ...[
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: _showSellerRatingDialog,
                              style: OutlinedButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8),
                                side: const BorderSide(color: Colors.orange),
                              ),
                              icon: const Icon(Icons.star,
                                  color: Colors.orange, size: 18),
                              label: const Text(
                                'Satıcıyı Puanla',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.orange,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Açıklama',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.item.description,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[400],
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _makeOffer,
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            side: const BorderSide(color: Colors.orange),
                          ),
                          icon: const Icon(Icons.local_offer,
                              color: Colors.orange),
                          label: const Text(
                            'Teklif Ver',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.orange,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Satıcıya mesaj gönderildi!'),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          icon: const Icon(Icons.message),
                          label: const Text(
                            'Mesaj Gönder',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
