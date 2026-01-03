import 'package:flutter/material.dart';
import 'package:event_module/event_module.dart';
import 'package:calendar_module/calendar_module.dart';
import 'package:core_module/core_module.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  final CalendarService _calendarService = CalendarService('nbr');
  final SessionManager _sessionManager = SessionManager('nbr');

  List<CalendarEvent> _upcomingEvents = [];
  List<CalendarEvent> _pastEvents = [];
  bool _isLoading = true;
  bool _showPast = false;

  @override
  void initState() {
    super.initState();
    _loadCalendarEvents();
  }

  Future<void> _loadCalendarEvents() async {
    setState(() => _isLoading = true);

    try {
      final user = await _sessionManager.getUser();
      if (user == null) {
        setState(() => _isLoading = false);
        return;
      }

      final upcoming = await _calendarService.getUpcomingEvents(user.id);
      final past = await _calendarService.getPastEvents(user.id);

      setState(() {
        _upcomingEvents = upcoming;
        _pastEvents = past;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _removeFromCalendar(CalendarEvent calendarEvent) async {
    try {
      await _calendarService.removeFromCalendar(calendarEvent.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Takvimden çıkarıldı'),
            duration: Duration(seconds: 2),
          ),
        );
      }

      _loadCalendarEvents();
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

  Future<void> _markAsCompleted(CalendarEvent calendarEvent) async {
    try {
      await _calendarService.markAsCompleted(calendarEvent.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tamamlandı olarak işaretlendi'),
            backgroundColor: Colors.green,
          ),
        );
      }

      _loadCalendarEvents();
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

  @override
  Widget build(BuildContext context) {
    final eventsToShow = _showPast ? _pastEvents : _upcomingEvents;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Takvim',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _showPast = !_showPast;
              });
            },
            child: Text(
              _showPast ? 'Yaklaşan' : 'Geçmiş',
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : eventsToShow.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _showPast ? Icons.history : Icons.event,
                        size: 80,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(height: 20),
                      Text(
                        _showPast
                            ? 'Geçmiş etkinlik yok'
                            : 'Yaklaşan etkinlik yok',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Bilet aldığınız etkinlikler burada görünür',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadCalendarEvents,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: eventsToShow.length,
                    itemBuilder: (context, index) {
                      final calendarEvent = eventsToShow[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ListTile(
                              leading: CircleAvatar(
                                backgroundColor:
                                    _showPast ? Colors.grey : Colors.purple,
                                child: Icon(
                                  _showPast ? Icons.check : Icons.event,
                                  color: Colors.white,
                                ),
                              ),
                              title: Text(
                                calendarEvent.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.calendar_today,
                                        size: 14,
                                        color: Colors.grey,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        DateFormatter.toFullDateTime(
                                            calendarEvent.eventDate),
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.location_on,
                                        size: 14,
                                        color: Colors.grey,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        calendarEvent.location,
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              trailing: PopupMenuButton<String>(
                                onSelected: (value) {
                                  if (value == 'complete') {
                                    _markAsCompleted(calendarEvent);
                                  } else if (value == 'remove') {
                                    _removeFromCalendar(calendarEvent);
                                  }
                                },
                                itemBuilder: (context) => [
                                  if (!_showPast && !calendarEvent.isCompleted)
                                    const PopupMenuItem(
                                      value: 'complete',
                                      child: Text('Tamamlandı İşaretle'),
                                    ),
                                  const PopupMenuItem(
                                    value: 'remove',
                                    child: Text('Takvimden Çıkar'),
                                  ),
                                ],
                              ),
                            ),
                            if (calendarEvent.reminderDate != null)
                              Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(16, 0, 16, 8),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.notifications,
                                      size: 16,
                                      color: Colors.orange,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Hatırlatma: ${DateFormatter.toRelativeTime(calendarEvent.reminderDate!)}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey[400],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            if (calendarEvent.isCompleted)
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(8),
                                color: Colors.green.withValues(alpha: 0.2),
                                child: const Row(
                                  children: [
                                    Icon(
                                      Icons.check_circle,
                                      size: 16,
                                      color: Colors.green,
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      'Tamamlandı',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.green,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
