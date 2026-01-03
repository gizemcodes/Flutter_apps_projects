import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import '../models/calendar_event.dart';

class CalendarService {
  final String appName;

  CalendarService(this.appName);

  // Local dosya yolunu al
  Future<String> _getLocalFilePath() async {
    final directory = await getApplicationDocumentsDirectory();
    return '${directory.path}/calendar_$appName.json';
  }

  // Takvim etkinliklerini oku
  Future<List<CalendarEvent>> _getCalendarEvents() async {
    try {
      final path = await _getLocalFilePath();
      final file = File(path);

      if (await file.exists()) {
        final contents = await file.readAsString();
        final List<dynamic> data = json.decode(contents);
        return data.map((json) => CalendarEvent.fromJson(json)).toList();
      }

      return [];
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Takvim okuma hatası: $e');
      }
      return [];
    }
  }

  // Takvim etkinliklerini kaydet
  Future<void> _saveCalendarEvents(List<CalendarEvent> events) async {
    try {
      final path = await _getLocalFilePath();
      final file = File(path);
      final data = events.map((e) => e.toJson()).toList();
      await file.writeAsString(json.encode(data), flush: true);
    } catch (e) {
      throw Exception('Takvim kaydedilemedi: $e');
    }
  }

  // Takvime etkinlik ekle
  Future<CalendarEvent> addToCalendar({
    required int userId,
    required int eventId,
    required String eventType,
    required String title,
    required String description,
    required DateTime eventDate,
    required String location,
    DateTime? reminderDate,
  }) async {
    try {
      final events = await _getCalendarEvents();

      // Aynı etkinlik zaten eklenmişse güncelle
      final existingIndex = events.indexWhere(
        (e) =>
            e.userId == userId &&
            e.eventId == eventId &&
            e.eventType == eventType,
      );

      if (existingIndex != -1) {
        throw Exception('Bu etkinlik zaten takvimde!');
      }

      // Yeni ID
      int newId = 1;
      if (events.isNotEmpty) {
        newId = events.map((e) => e.id).reduce((a, b) => a > b ? a : b) + 1;
      }

      final calendarEvent = CalendarEvent(
        id: newId,
        appName: appName,
        userId: userId,
        eventId: eventId,
        eventType: eventType,
        title: title,
        description: description,
        eventDate: eventDate,
        reminderDate: reminderDate,
        location: location,
        createdAt: DateTime.now(),
      );

      events.add(calendarEvent);
      await _saveCalendarEvents(events);

      return calendarEvent;
    } catch (e) {
      throw Exception('Takvime eklenemedi: $e');
    }
  }

  // Kullanıcının takvim etkinliklerini getir
  Future<List<CalendarEvent>> getUserCalendarEvents(int userId) async {
    try {
      final events = await _getCalendarEvents();
      return events.where((e) => e.userId == userId).toList()
        ..sort((a, b) => a.eventDate.compareTo(b.eventDate));
    } catch (e) {
      return [];
    }
  }

  // Belirli tarih aralığındaki etkinlikleri getir
  Future<List<CalendarEvent>> getEventsByDateRange({
    required int userId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final events = await getUserCalendarEvents(userId);
      return events.where((e) {
        return e.eventDate.isAfter(startDate) && e.eventDate.isBefore(endDate);
      }).toList();
    } catch (e) {
      return [];
    }
  }

  // Bugünün etkinliklerini getir
  Future<List<CalendarEvent>> getTodayEvents(int userId) async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);

    return getEventsByDateRange(
      userId: userId,
      startDate: startOfDay,
      endDate: endOfDay,
    );
  }

  // Gelecek etkinlikleri getir
  Future<List<CalendarEvent>> getUpcomingEvents(int userId) async {
    try {
      final events = await getUserCalendarEvents(userId);
      final now = DateTime.now();
      return events
          .where((e) => e.eventDate.isAfter(now) && !e.isCompleted)
          .toList();
    } catch (e) {
      return [];
    }
  }

  // Geçmiş etkinlikleri getir
  Future<List<CalendarEvent>> getPastEvents(int userId) async {
    try {
      final events = await getUserCalendarEvents(userId);
      final now = DateTime.now();
      return events.where((e) => e.eventDate.isBefore(now)).toList()
        ..sort((a, b) => b.eventDate.compareTo(a.eventDate)); // Yeniden eskiye
    } catch (e) {
      return [];
    }
  }

  // Etkinliği tamamlanmış olarak işaretle
  Future<void> markAsCompleted(int eventId) async {
    try {
      final events = await _getCalendarEvents();
      final index = events.indexWhere((e) => e.id == eventId);

      if (index != -1) {
        events[index] = events[index].copyWith(isCompleted: true);
        await _saveCalendarEvents(events);
      }
    } catch (e) {
      throw Exception('Etkinlik güncellenemedi: $e');
    }
  }

  // Hatırlatma saati ayarla
  Future<void> setReminder(int eventId, DateTime reminderDate) async {
    try {
      final events = await _getCalendarEvents();
      final index = events.indexWhere((e) => e.id == eventId);

      if (index != -1) {
        events[index] = events[index].copyWith(reminderDate: reminderDate);
        await _saveCalendarEvents(events);
      }
    } catch (e) {
      throw Exception('Hatırlatma ayarlanamadı: $e');
    }
  }

  // Hatırlatılacak etkinlikleri getir (şimdiden sonraki 24 saat)
  Future<List<CalendarEvent>> getPendingReminders(int userId) async {
    try {
      final events = await getUserCalendarEvents(userId);
      final now = DateTime.now();
      final tomorrow = now.add(const Duration(hours: 24));

      return events.where((e) {
        if (e.reminderDate == null) return false;
        return e.reminderDate!.isAfter(now) &&
            e.reminderDate!.isBefore(tomorrow) &&
            !e.isCompleted;
      }).toList();
    } catch (e) {
      return [];
    }
  }

  // Etkinliği takvimden sil
  Future<void> removeFromCalendar(int eventId) async {
    try {
      final events = await _getCalendarEvents();
      events.removeWhere((e) => e.id == eventId);
      await _saveCalendarEvents(events);
    } catch (e) {
      throw Exception('Takvimden silinemedi: $e');
    }
  }

  // Kullanıcının tüm etkinliklerini sil
  Future<void> clearUserCalendar(int userId) async {
    try {
      final events = await _getCalendarEvents();
      events.removeWhere((e) => e.userId == userId);
      await _saveCalendarEvents(events);
    } catch (e) {
      throw Exception('Takvim temizlenemedi: $e');
    }
  }

  // Belirli bir ay için etkinlik sayısını al (takvim görünümü için)
  Future<Map<int, int>> getMonthEventCounts(
      int userId, int year, int month) async {
    try {
      final events = await getUserCalendarEvents(userId);
      final monthEvents = events.where((e) {
        return e.eventDate.year == year && e.eventDate.month == month;
      });

      final counts = <int, int>{};
      for (var event in monthEvents) {
        final day = event.eventDate.day;
        counts[day] = (counts[day] ?? 0) + 1;
      }

      return counts;
    } catch (e) {
      return {};
    }
  }
}
