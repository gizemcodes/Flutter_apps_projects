import 'package:flutter/material.dart';
import 'package:event_module/event_module.dart';
import 'package:core_module/core_module.dart';
import 'package:favorites_module/favorites_module.dart';
import 'package:calendar_module/calendar_module.dart';
import 'package:rating_module/rating_module.dart';

class EventDetailScreen extends StatefulWidget {
  final Event event;

  const EventDetailScreen({
    super.key,
    required this.event,
  });

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  final EventService _eventService = EventService('assets/data');
  final FavoritesService _favoritesService = FavoritesService('nbr');
  final CalendarService _calendarService = CalendarService('nbr');
  final RatingService _ratingService = RatingService('nbr');
  final SessionManager _sessionManager = SessionManager('nbr');

  int _ticketCount = 1;
  bool _isFavorite = false;
  bool _isInCalendar = false;

  Rating? _userRating;
  double _averageRating = 0.0;
  int _ratingCount = 0;
  Map<int, int> _distribution = {};

  @override
  void initState() {
    super.initState();
    _checkFavorite();
    _checkCalendar();
    _loadRatings();
  }

  Future<void> _checkFavorite() async {
    final isFav = await _favoritesService.isFavorite(widget.event.id, 'event');
    setState(() {
      _isFavorite = isFav;
    });
  }

  Future<void> _checkCalendar() async {
    final sessionManager = SessionManager('nbr');
    final user = await sessionManager.getUser();

    if (user != null) {
      final events = await _calendarService.getUserCalendarEvents(user.id);
      final isIn = events.any((e) => e.eventId == widget.event.id);
      setState(() {
        _isInCalendar = isIn;
      });
    }
  }

  Future<void> _loadRatings() async {
    final user = await _sessionManager.getUser();
    if (user == null) return;

    final userRating = await _ratingService.getUserRating(
      widget.event.id,
      'event',
      user.id,
    );

    final average = await _ratingService.getAverageRating(
      widget.event.id,
      'event',
    );

    final count = await _ratingService.getRatingCount(
      widget.event.id,
      'event',
    );

    final dist = await _ratingService.getRatingDistribution(
      widget.event.id,
      'event',
    );

    setState(() {
      _userRating = userRating;
      _averageRating = average;
      _ratingCount = count;
      _distribution = dist;
    });
  }

  Future<void> _toggleFavorite() async {
    if (_isFavorite) {
      await _favoritesService.removeFavorite(widget.event.id, 'event');
    } else {
      await _favoritesService.addFavorite(widget.event.id, 'event');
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

  Future<void> _toggleCalendar() async {
    try {
      final sessionManager = SessionManager('nbr');
      final user = await sessionManager.getUser();

      if (user == null) {
        throw Exception('Lütfen giriş yapın');
      }

      if (_isInCalendar) {
        final events = await _calendarService.getUserCalendarEvents(user.id);
        final calendarEvent =
            events.firstWhere((e) => e.eventId == widget.event.id);
        await _calendarService.removeFromCalendar(calendarEvent.id);
      } else {
        final reminderDate =
            widget.event.date.subtract(const Duration(hours: 1));

        await _calendarService.addToCalendar(
          userId: user.id,
          eventId: widget.event.id,
          eventType: 'event',
          title: widget.event.title,
          description: widget.event.description,
          eventDate: widget.event.date,
          location: widget.event.location,
          reminderDate: reminderDate,
        );
      }

      setState(() {
        _isInCalendar = !_isInCalendar;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isInCalendar
                ? 'Takvime eklendi (1 saat öncesi hatırlatma)'
                : 'Takvimden çıkarıldı'),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: $e')),
        );
      }
    }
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
          title: const Text('Etkinliği Puanla'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.event.title,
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
                        color: Colors.purple,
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
                    hintText: 'Bu etkinlik hakkında düşünceleriniz...',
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
                    widget.event.id,
                    'event',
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
                backgroundColor: Colors.purple,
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
          itemId: widget.event.id,
          itemType: 'event',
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

  Future<void> _purchaseTicket() async {
    try {
      final sessionManager = SessionManager('nbr');
      final user = await sessionManager.getUser();

      if (user == null) {
        throw Exception('Lütfen giriş yapın');
      }

      await _eventService.purchaseTicket(
        eventId: widget.event.id,
        userId: user.id,
        quantity: _ticketCount,
      );

      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Başarılı!'),
            content: Text(
              '$_ticketCount adet bilet satın alındı!\nToplam: ₺${(widget.event.price * _ticketCount).toStringAsFixed(0)}',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                child: const Text('Tamam'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: $e')),
        );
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
              background: Image.network(
                widget.event.image,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stack) {
                  return Container(
                    color: Colors.grey[800],
                    child: const Center(
                      child: Icon(
                        Icons.event,
                        size: 80,
                        color: Colors.white54,
                      ),
                    ),
                  );
                },
              ),
            ),
            actions: [
              IconButton(
                icon: Icon(
                  _isInCalendar ? Icons.event : Icons.event_available,
                  color: _isInCalendar ? Colors.green : Colors.white,
                ),
                onPressed: _toggleCalendar,
              ),
              IconButton(
                icon: Icon(
                  _isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: _isFavorite ? Colors.purple : Colors.white,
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
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.purple.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      widget.event.category,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.event.title,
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
                      const Icon(Icons.calendar_today, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        DateFormatter.toFullDateTime(widget.event.date),
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.location_on, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        widget.event.location,
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.confirmation_number, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        '${widget.event.availableTickets} bilet kaldı',
                        style: const TextStyle(fontSize: 16),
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
                      child: OutlinedButton.icon(
                        onPressed: _showRatingDialog,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          side: const BorderSide(color: Colors.purple),
                        ),
                        icon: const Icon(Icons.star, color: Colors.purple),
                        label: const Text(
                          'Bu Etkinliği Puanla',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.purple,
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
                  const Text(
                    'Açıklama',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.event.description,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[400],
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Bilet Sayısı',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        onPressed: _ticketCount > 1
                            ? () {
                                setState(() {
                                  _ticketCount--;
                                });
                              }
                            : null,
                        icon: const Icon(Icons.remove_circle_outline),
                        iconSize: 40,
                      ),
                      const SizedBox(width: 24),
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: Colors.purple.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(
                            '$_ticketCount',
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 24),
                      IconButton(
                        onPressed: _ticketCount < 10
                            ? () {
                                setState(() {
                                  _ticketCount++;
                                });
                              }
                            : null,
                        icon: const Icon(Icons.add_circle_outline),
                        iconSize: 40,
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
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Toplam',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[400],
                              ),
                            ),
                            Text(
                              '₺${(widget.event.price * _ticketCount).toStringAsFixed(0)}',
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.purple,
                              ),
                            ),
                          ],
                        ),
                        ElevatedButton(
                          onPressed: _purchaseTicket,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.purple,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 32,
                              vertical: 16,
                            ),
                          ),
                          child: const Text(
                            'Satın Al',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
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
