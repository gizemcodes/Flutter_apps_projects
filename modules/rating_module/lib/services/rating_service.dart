import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import '../models/rating.dart';

class RatingService {
  final String appName;

  RatingService(this.appName);

  // Local dosya yolunu al
  Future<String> _getLocalFilePath() async {
    final directory = await getApplicationDocumentsDirectory();
    return '${directory.path}/ratings_$appName.json';
  }

  // Tüm puanları oku
  Future<List<Rating>> _getRatings() async {
    try {
      final path = await _getLocalFilePath();
      final file = File(path);

      if (await file.exists()) {
        final contents = await file.readAsString();
        final List<dynamic> data = json.decode(contents);
        return data.map((json) => Rating.fromJson(json)).toList();
      }

      return [];
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Rating okuma hatası: $e');
      }
      return [];
    }
  }

  // Puanları kaydet
  Future<void> _saveRatings(List<Rating> ratings) async {
    try {
      final path = await _getLocalFilePath();
      final file = File(path);
      final data = ratings.map((r) => r.toJson()).toList();
      await file.writeAsString(json.encode(data), flush: true);
    } catch (e) {
      throw Exception('Puanlar kaydedilemedi: $e');
    }
  }

  // Puan ekle veya güncelle
  Future<Rating> addOrUpdateRating({
    required int itemId,
    required String itemType,
    required int userId,
    required int score,
    String? review,
  }) async {
    if (score < 1 || score > 5) {
      throw Exception('Puan 1-5 arasında olmalı');
    }

    try {
      final ratings = await _getRatings();

      // Kullanıcının bu item için mevcut puanı var mı?
      final existingIndex = ratings.indexWhere(
        (r) =>
            r.itemId == itemId && r.itemType == itemType && r.userId == userId,
      );

      if (existingIndex != -1) {
        // Güncelle
        final updated = Rating(
          id: ratings[existingIndex].id,
          appName: appName,
          itemId: itemId,
          itemType: itemType,
          userId: userId,
          score: score,
          review: review,
          createdAt: ratings[existingIndex].createdAt,
        );
        ratings[existingIndex] = updated;
        await _saveRatings(ratings);
        return updated;
      } else {
        // Yeni ekle
        int newId = 1;
        if (ratings.isNotEmpty) {
          newId = ratings.map((r) => r.id).reduce((a, b) => a > b ? a : b) + 1;
        }

        final newRating = Rating(
          id: newId,
          appName: appName,
          itemId: itemId,
          itemType: itemType,
          userId: userId,
          score: score,
          review: review,
          createdAt: DateTime.now(),
        );

        ratings.add(newRating);
        await _saveRatings(ratings);
        return newRating;
      }
    } catch (e) {
      throw Exception('Puan eklenemedi: $e');
    }
  }

  // Kullanıcının puanını al
  Future<Rating?> getUserRating(int itemId, String itemType, int userId) async {
    try {
      final ratings = await _getRatings();
      return ratings.firstWhere(
        (r) =>
            r.itemId == itemId && r.itemType == itemType && r.userId == userId,
        orElse: () => throw Exception('Not found'),
      );
    } catch (e) {
      return null;
    }
  }

  // Bir item'ın tüm puanlarını al
  Future<List<Rating>> getItemRatings(int itemId, String itemType) async {
    try {
      final ratings = await _getRatings();
      return ratings
          .where((r) => r.itemId == itemId && r.itemType == itemType)
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (e) {
      return [];
    }
  }

  // Ortalama puanı hesapla
  Future<double> getAverageRating(int itemId, String itemType) async {
    try {
      final ratings = await getItemRatings(itemId, itemType);

      if (ratings.isEmpty) return 0.0;

      final total = ratings.fold<int>(0, (sum, r) => sum + r.score);
      return total / ratings.length;
    } catch (e) {
      return 0.0;
    }
  }

  // Puan dağılımını al (kaç kişi kaç yıldız vermiş)
  Future<Map<int, int>> getRatingDistribution(
    int itemId,
    String itemType,
  ) async {
    try {
      final ratings = await getItemRatings(itemId, itemType);

      final distribution = <int, int>{1: 0, 2: 0, 3: 0, 4: 0, 5: 0};

      for (var rating in ratings) {
        distribution[rating.score] = (distribution[rating.score] ?? 0) + 1;
      }

      return distribution;
    } catch (e) {
      return {1: 0, 2: 0, 3: 0, 4: 0, 5: 0};
    }
  }

  // Toplam puan sayısını al
  Future<int> getRatingCount(int itemId, String itemType) async {
    try {
      final ratings = await getItemRatings(itemId, itemType);
      return ratings.length;
    } catch (e) {
      return 0;
    }
  }

  // Puanı sil
  Future<void> deleteRating(int itemId, String itemType, int userId) async {
    try {
      final ratings = await _getRatings();
      ratings.removeWhere(
        (r) =>
            r.itemId == itemId && r.itemType == itemType && r.userId == userId,
      );
      await _saveRatings(ratings);
    } catch (e) {
      throw Exception('Puan silinemedi: $e');
    }
  }
}
