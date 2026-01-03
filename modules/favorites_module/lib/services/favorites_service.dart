import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/favorite.dart';

class FavoritesService {
  final String appName;

  FavoritesService(this.appName);

  // Local dosya yolunu al
  Future<String> _getLocalFilePath() async {
    final directory = await getApplicationDocumentsDirectory();
    return '${directory.path}/favorites_$appName.json';
  }

  // Favorileri oku
  Future<List<Favorite>> getFavorites() async {
    try {
      final path = await _getLocalFilePath();
      final file = File(path);

      if (await file.exists()) {
        final contents = await file.readAsString();
        final List<dynamic> data = json.decode(contents);
        return data.map((json) => Favorite.fromJson(json)).toList();
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  // Favorileri kaydet
  Future<void> _saveFavorites(List<Favorite> favorites) async {
    try {
      final path = await _getLocalFilePath();
      final file = File(path);
      final data = favorites.map((f) => f.toJson()).toList();
      await file.writeAsString(json.encode(data), flush: true);
    } catch (e) {
      throw Exception('Favoriler kaydedilemedi: $e');
    }
  }

  // Favori ekle
  Future<void> addFavorite(int itemId, String itemType) async {
    try {
      final favorites = await getFavorites();

      // Zaten favori mi?
      if (favorites.any((f) => f.itemId == itemId && f.itemType == itemType)) {
        return;
      }

      // Yeni ID oluştur
      int newId = 1;
      if (favorites.isNotEmpty) {
        newId = favorites.map((f) => f.id).reduce((a, b) => a > b ? a : b) + 1;
      }

      final favorite = Favorite(
        id: newId,
        appName: appName,
        itemId: itemId,
        itemType: itemType,
        createdAt: DateTime.now(),
      );

      favorites.add(favorite);
      await _saveFavorites(favorites);
    } catch (e) {
      throw Exception('Favori eklenemedi: $e');
    }
  }

  // Favoriden çıkar
  Future<void> removeFavorite(int itemId, String itemType) async {
    try {
      final favorites = await getFavorites();
      favorites.removeWhere(
        (f) => f.itemId == itemId && f.itemType == itemType,
      );
      await _saveFavorites(favorites);
    } catch (e) {
      throw Exception('Favoriden çıkarılamadı: $e');
    }
  }

  // Favori mi kontrol et
  Future<bool> isFavorite(int itemId, String itemType) async {
    try {
      final favorites = await getFavorites();
      return favorites.any((f) => f.itemId == itemId && f.itemType == itemType);
    } catch (e) {
      return false;
    }
  }

  // Favori sayısını al
  Future<int> getFavoriteCount() async {
    try {
      final favorites = await getFavorites();
      return favorites.length;
    } catch (e) {
      return 0;
    }
  }

  // Belirli tür için favori ID'lerini al
  Future<List<int>> getFavoriteIds(String itemType) async {
    try {
      final favorites = await getFavorites();
      return favorites
          .where((f) => f.itemType == itemType)
          .map((f) => f.itemId)
          .toList();
    } catch (e) {
      return [];
    }
  }
}
