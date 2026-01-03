import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import '../models/recommendation.dart';

class RecommendationService {
  final String appName;

  RecommendationService(this.appName);

  // Local dosya yolunu al
  Future<String> _getLocalFilePath() async {
    final directory = await getApplicationDocumentsDirectory();
    return '${directory.path}/recommendations_$appName.json';
  }

  // Önerileri oku
  Future<List<Recommendation>> _getRecommendations() async {
    try {
      final path = await _getLocalFilePath();
      final file = File(path);

      if (await file.exists()) {
        final contents = await file.readAsString();
        final List<dynamic> data = json.decode(contents);
        return data.map((json) => Recommendation.fromJson(json)).toList();
      }

      return [];
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Öneri okuma hatası: $e');
      }
      return [];
    }
  }

  // Önerileri kaydet
  Future<void> _saveRecommendations(
      List<Recommendation> recommendations) async {
    try {
      final path = await _getLocalFilePath();
      final file = File(path);
      final data = recommendations.map((r) => r.toJson()).toList();
      await file.writeAsString(json.encode(data), flush: true);
    } catch (e) {
      throw Exception('Öneriler kaydedilemedi: $e');
    }
  }

  // Kullanıcı için öneriler oluştur
  Future<List<Recommendation>> generateRecommendations({
    required int userId,
    required List<int> likedItemIds,
    required List<Map<String, dynamic>> allItems, // Tüm film/etkinlik/ürünler
    required String itemType,
    int maxRecommendations = 10,
  }) async {
    try {
      if (likedItemIds.isEmpty || allItems.isEmpty) {
        return [];
      }

      final recommendations = <Recommendation>[];

      // Beğenilen itemleri bul
      final likedItems =
          allItems.where((item) => likedItemIds.contains(item['id'])).toList();

      // Beğenilmeyen itemleri bul
      final notLikedItems =
          allItems.where((item) => !likedItemIds.contains(item['id'])).toList();

      // Her beğenilmeyen item için skor hesapla
      for (var item in notLikedItems) {
        double score = 0.0;
        String reason = 'Önerilir';

        // Genre/kategori benzerliği
        if (item.containsKey('genre') || item.containsKey('category')) {
          final itemGenre = item['genre'] ?? item['category'];
          final matchingGenres = likedItems.where((liked) {
            final likedGenre = liked['genre'] ?? liked['category'];
            return likedGenre == itemGenre;
          }).length;

          if (matchingGenres > 0) {
            score += 0.5;
            reason = 'Beğendiğin $itemGenre türünden';
          }
        }

        // Rating/puan benzerliği
        if (item.containsKey('rating')) {
          final avgLikedRating = likedItems
                  .map((i) => i['rating'] as double)
                  .reduce((a, b) => a + b) /
              likedItems.length;

          final itemRating = item['rating'] as double;
          if ((itemRating - avgLikedRating).abs() < 1.0) {
            score += 0.3;
            reason += ', yüksek puanlı';
          }
        }

        // Year/tarih yakınlığı (filmler için)
        if (item.containsKey('year')) {
          final avgLikedYear =
              likedItems.map((i) => i['year'] as int).reduce((a, b) => a + b) /
                  likedItems.length;

          final itemYear = item['year'] as int;
          if ((itemYear - avgLikedYear).abs() < 5) {
            score += 0.2;
          }
        }

        // Öneri oluştur (score > 0.3 ise)
        if (score > 0.3) {
          recommendations.add(Recommendation(
            id: recommendations.length + 1,
            appName: appName,
            userId: userId,
            itemId: item['id'],
            itemType: itemType,
            score: score,
            reason: reason,
            createdAt: DateTime.now(),
          ));
        }
      }

      // Skora göre sırala (en yüksek önce)
      recommendations.sort((a, b) => b.score.compareTo(a.score));

      // Maksimum sayı kadar al
      final topRecommendations =
          recommendations.take(maxRecommendations).toList();

      // Kaydet
      await _saveRecommendations(topRecommendations);

      return topRecommendations;
    } catch (e) {
      throw Exception('Öneriler oluşturulamadı: $e');
    }
  }

  // Kullanıcının önerilerini getir
  Future<List<Recommendation>> getUserRecommendations(int userId) async {
    try {
      final recommendations = await _getRecommendations();
      return recommendations.where((r) => r.userId == userId).toList()
        ..sort((a, b) => b.score.compareTo(a.score));
    } catch (e) {
      return [];
    }
  }

  // Öneri ID'lerini getir (sadece item ID'leri)
  Future<List<int>> getRecommendedItemIds(int userId) async {
    try {
      final recommendations = await getUserRecommendations(userId);
      return recommendations.map((r) => r.itemId).toList();
    } catch (e) {
      return [];
    }
  }

  // Önerileri temizle
  Future<void> clearRecommendations(int userId) async {
    try {
      final recommendations = await _getRecommendations();
      recommendations.removeWhere((r) => r.userId == userId);
      await _saveRecommendations(recommendations);
    } catch (e) {
      throw Exception('Öneriler temizlenemedi: $e');
    }
  }
}
