import 'dart:convert';
import 'package:flutter/services.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

import '../models/event.dart';
import '../models/ticket.dart';

class EventService {
  final String dataPath;

  EventService(this.dataPath);

  // Local dosya yolunu al
  Future<String> _getLocalFilePath(String fileName) async {
    final directory = await getApplicationDocumentsDirectory();
    return '${directory.path}/$fileName';
  }

  // Tüm etkinlikleri getir
  Future<List<Event>> getAllEvents() async {
    try {
      final String response =
          await rootBundle.loadString('$dataPath/events.json');
      final List<dynamic> data = json.decode(response);
      return data.map((json) => Event.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  // Kategoriye göre filtrele
  Future<List<Event>> getEventsByCategory(String category) async {
    final allEvents = await getAllEvents();
    return allEvents.where((event) => event.category == category).toList();
  }

  // Gelecekteki etkinlikleri getir
  Future<List<Event>> getUpcomingEvents() async {
    final allEvents = await getAllEvents();
    final now = DateTime.now();
    return allEvents.where((event) => event.date.isAfter(now)).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  // Biletleri al
  Future<List<Ticket>> _getTickets() async {
    try {
      // Önce local storage'dan oku
      final localPath = await _getLocalFilePath('purchased_tickets.json');
      final localFile = File(localPath);

      if (await localFile.exists()) {
        final contents = await localFile.readAsString();
        final List<dynamic> data = json.decode(contents);
        return data.map((json) => Ticket.fromJson(json)).toList();
      }

      // Local'de yoksa assets'ten oku
      final String response =
          await rootBundle.loadString('$dataPath/purchased_tickets.json');
      final List<dynamic> data = json.decode(response);
      return data.map((json) => Ticket.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  // Biletleri kaydet
  Future<void> _saveTickets(List<Ticket> tickets) async {
    try {
      final localPath = await _getLocalFilePath('purchased_tickets.json');
      final file = File(localPath);
      final data = tickets.map((t) => t.toJson()).toList();
      await file.writeAsString(json.encode(data), flush: true);
    } catch (e) {
      throw Exception('Biletler kaydedilemedi: $e');
    }
  }

  // Bilet satın al
  Future<Ticket> purchaseTicket({
    required int eventId,
    required int userId,
    required int quantity,
  }) async {
    try {
      // Etkinliği bul
      final events = await getAllEvents();
      final event = events.firstWhere((e) => e.id == eventId);

      // Mevcut biletleri al
      final tickets = await _getTickets();

      // Yeni ID oluştur
      int newId = 1;
      if (tickets.isNotEmpty) {
        newId = tickets.map((t) => t.id).reduce((a, b) => a > b ? a : b) + 1;
      }

      // Bilet oluştur
      final ticket = Ticket(
        id: newId,
        eventId: eventId,
        userId: userId,
        quantity: quantity,
        totalPrice: event.price * quantity,
        purchaseDate: DateTime.now(),
        qrCode: 'QR-${DateTime.now().millisecondsSinceEpoch}',
      );

      // Listeye ekle ve kaydet
      tickets.add(ticket);
      await _saveTickets(tickets);

      return ticket;
    } catch (e) {
      throw Exception('Bilet alınamadı: $e');
    }
  }

  // Kullanıcının biletlerini getir
  Future<List<Ticket>> getUserTickets(int userId) async {
    try {
      final allTickets = await _getTickets();
      return allTickets.where((ticket) => ticket.userId == userId).toList()
        ..sort((a, b) => b.purchaseDate.compareTo(a.purchaseDate));
    } catch (e) {
      return [];
    }
  }

  // Bilet detaylarını getir (etkinlik bilgisiyle birlikte)
  Future<Map<String, dynamic>> getTicketWithEvent(int ticketId) async {
    try {
      final tickets = await _getTickets();
      final ticket = tickets.firstWhere((t) => t.id == ticketId);

      final events = await getAllEvents();
      final event = events.firstWhere((e) => e.id == ticket.eventId);

      return {
        'ticket': ticket,
        'event': event,
      };
    } catch (e) {
      throw Exception('Bilet bulunamadı');
    }
  }
}
