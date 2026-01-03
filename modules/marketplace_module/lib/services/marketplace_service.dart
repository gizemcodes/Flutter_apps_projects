import 'dart:convert';
import 'package:flutter/services.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

import '../models/item.dart';
import '../models/message.dart';

class MarketplaceService {
  final String dataPath;

  MarketplaceService(this.dataPath);

  // Local dosya yolunu al
  Future<String> _getLocalFilePath(String fileName) async {
    final directory = await getApplicationDocumentsDirectory();
    return '${directory.path}/$fileName';
  }

  // Tüm ürünleri getir
  Future<List<Item>> _getAllItems() async {
    try {
      // Önce local storage'dan oku
      final localPath = await _getLocalFilePath('items.json');
      final localFile = File(localPath);

      if (await localFile.exists()) {
        final contents = await localFile.readAsString();
        final List<dynamic> data = json.decode(contents);
        return data.map((json) => Item.fromJson(json)).toList();
      }

      // Local'de yoksa assets'ten oku
      final String response =
          await rootBundle.loadString('$dataPath/items.json');
      final List<dynamic> data = json.decode(response);
      return data.map((json) => Item.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  // Ürünleri kaydet
  Future<void> _saveItems(List<Item> items) async {
    try {
      final localPath = await _getLocalFilePath('items.json');
      final file = File(localPath);
      final data = items.map((i) => i.toJson()).toList();
      await file.writeAsString(json.encode(data), flush: true);
    } catch (e) {
      throw Exception('Ürünler kaydedilemedi: $e');
    }
  }

  // En son eklenen ürünler
  Future<List<Item>> getLatestItems({int limit = 20}) async {
    final allItems = await _getAllItems();
    return allItems.take(limit).toList();
  }

  // Kategoriye göre filtrele
  Future<List<Item>> getItemsByCategory(String category) async {
    final allItems = await _getAllItems();
    return allItems.where((item) => item.category == category).toList();
  }

  // Satıcının ürünleri
  Future<List<Item>> getSellerItems(int sellerId) async {
    final allItems = await _getAllItems();
    return allItems.where((item) => item.sellerId == sellerId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  // Ürün ekle
  Future<Item> addItem({
    required String title,
    required String category,
    required double price,
    required String condition,
    required String location,
    required int sellerId,
    required List<String> images,
    required String description,
  }) async {
    try {
      final items = await _getAllItems();

      // Yeni ID oluştur
      int newId = 1;
      if (items.isNotEmpty) {
        newId = items.map((i) => i.id).reduce((a, b) => a > b ? a : b) + 1;
      }

      // Ürün oluştur
      final item = Item(
        id: newId,
        title: title,
        category: category,
        price: price,
        condition: condition,
        location: location,
        sellerId: sellerId,
        images: images,
        description: description,
        createdAt: DateTime.now(),
      );

      // Listeye ekle ve kaydet
      items.insert(0, item); // En başa ekle (en yeni)
      await _saveItems(items);

      return item;
    } catch (e) {
      throw Exception('Ürün eklenemedi: $e');
    }
  }

  // Ürün detayı
  Future<Item> getItemById(int itemId) async {
    try {
      final items = await _getAllItems();
      return items.firstWhere((item) => item.id == itemId);
    } catch (e) {
      throw Exception('Ürün bulunamadı');
    }
  }

  // Mesajları getir (placeholder - şimdilik kullanılmıyor)
  Future<List<Message>> getConversation(int itemId, int userId) async {
    try {
      final String response =
          await rootBundle.loadString('$dataPath/messages.json');
      final List<dynamic> data = json.decode(response);
      final messages = data.map((json) => Message.fromJson(json)).toList();
      return messages
          .where((msg) =>
              msg.itemId == itemId &&
              (msg.senderId == userId || msg.receiverId == userId))
          .toList();
    } catch (e) {
      return [];
    }
  }

  // Mesaj gönder (placeholder - şimdilik kullanılmıyor)
  Future<void> sendMessage({
    required int itemId,
    required int senderId,
    required int receiverId,
    required String content,
  }) async {
    // Şimdilik boş - ileride eklenebilir
  }
}
