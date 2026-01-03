import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import '../models/movie.dart';

class MovieService {
  final String dataPath;

  MovieService(this.dataPath);

  Future<String> _getLocalFilePath(String filename) async {
    final directory = await getApplicationDocumentsDirectory();
    return '${directory.path}/$filename';
  }

  Future<List<Movie>> getAllMovies() async {
    try {
      final String response =
          await rootBundle.loadString('$dataPath/movies.json');
      final List<dynamic> data = json.decode(response);
      return data.map((json) => Movie.fromJson(json)).toList();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Film yükleme hatası: $e');
      }
      return [];
    }
  }

  // ==================== WATCHED (İZLEDİM - NÖTR) ====================

  Future<void> watchMovie(int movieId) async {
    try {
      final watchedIds = await _getWatchedIds();
      if (!watchedIds.contains(movieId)) {
        watchedIds.add(movieId);
        await _saveWatchedIds(watchedIds);
      }
    } catch (e) {
      throw Exception('Film izlendi olarak işaretlenemedi: $e');
    }
  }

  Future<List<int>> _getWatchedIds() async {
    try {
      final path = await _getLocalFilePath('watched_movies.json');
      final file = File(path);

      if (await file.exists()) {
        final contents = await file.readAsString();
        final List<dynamic> data = json.decode(contents);
        return data.cast<int>();
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  Future<void> _saveWatchedIds(List<int> ids) async {
    final path = await _getLocalFilePath('watched_movies.json');
    final file = File(path);
    await file.writeAsString(json.encode(ids), flush: true);
  }

  Future<List<Movie>> getWatchedMovies() async {
    try {
      final watchedIds = await _getWatchedIds();
      final allMovies = await getAllMovies();
      return allMovies.where((movie) => watchedIds.contains(movie.id)).toList();
    } catch (e) {
      return [];
    }
  }

  // ==================== DISLIKED (SEVMEDİM) ====================

  Future<void> dislikeMovie(int movieId) async {
    try {
      final dislikedIds = await _getDislikedIds();
      if (!dislikedIds.contains(movieId)) {
        dislikedIds.add(movieId);
        await _saveDislikedIds(dislikedIds);
      }
    } catch (e) {
      throw Exception('Film beğenilmedi olarak işaretlenemedi: $e');
    }
  }

  Future<List<int>> _getDislikedIds() async {
    try {
      final path = await _getLocalFilePath('disliked_movies.json');
      final file = File(path);

      if (await file.exists()) {
        final contents = await file.readAsString();
        final List<dynamic> data = json.decode(contents);
        return data.cast<int>();
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  Future<void> _saveDislikedIds(List<int> ids) async {
    final path = await _getLocalFilePath('disliked_movies.json');
    final file = File(path);
    await file.writeAsString(json.encode(ids), flush: true);
  }

  Future<List<Movie>> getDislikedMovies() async {
    try {
      final dislikedIds = await _getDislikedIds();
      final allMovies = await getAllMovies();
      return allMovies
          .where((movie) => dislikedIds.contains(movie.id))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> undislikeMovie(int movieId) async {
    try {
      final dislikedIds = await _getDislikedIds();
      dislikedIds.remove(movieId);
      await _saveDislikedIds(dislikedIds);
    } catch (e) {
      throw Exception('Beğenme durumu kaldırılamadı: $e');
    }
  }

  // ==================== SKIPPED (SONRA İZLERİM - WATCHLIST) ====================

  Future<void> skipMovie(int movieId) async {
    try {
      final skippedIds = await _getSkippedIds();
      if (!skippedIds.contains(movieId)) {
        skippedIds.add(movieId);
        await _saveSkippedIds(skippedIds);
      }
    } catch (e) {
      throw Exception('Film atlama listesine eklenemedi: $e');
    }
  }

  Future<List<int>> _getSkippedIds() async {
    try {
      final path = await _getLocalFilePath('skipped_movies.json');
      final file = File(path);

      if (await file.exists()) {
        final contents = await file.readAsString();
        final List<dynamic> data = json.decode(contents);
        return data.cast<int>();
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  Future<void> _saveSkippedIds(List<int> ids) async {
    final path = await _getLocalFilePath('skipped_movies.json');
    final file = File(path);
    await file.writeAsString(json.encode(ids), flush: true);
  }

  Future<List<Movie>> getSkippedMovies() async {
    try {
      final skippedIds = await _getSkippedIds();
      final allMovies = await getAllMovies();
      return allMovies.where((movie) => skippedIds.contains(movie.id)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> unskipMovie(int movieId) async {
    try {
      final skippedIds = await _getSkippedIds();
      skippedIds.remove(movieId);
      await _saveSkippedIds(skippedIds);
    } catch (e) {
      throw Exception('Film izlenecekler listesinden çıkarılamadı: $e');
    }
  }

  // ==================== UTILITY & COMBINED ====================

  // TÜM izlenen filmler (watched + loved + disliked)
  Future<List<Movie>> getAllWatchedMovies() async {
    try {
      final watchedIds = await _getWatchedIds();
      final dislikedIds = await _getDislikedIds();

      // favorites_module'den sevilen filmleri al
      // Şimdilik import yok, sonra ekleyeceğiz

      final allWatchedIds = <int>{
        ...watchedIds,
        ...dislikedIds,
        // ...lovedIds // favorites_module entegrasyonu sonra
      }.toList();

      final allMovies = await getAllMovies();
      return allMovies
          .where((movie) => allWatchedIds.contains(movie.id))
          .toList();
    } catch (e) {
      return [];
    }
  }

  // Film izlendi mi? (her türlü izlenme)
  Future<bool> isWatched(int movieId) async {
    final watchedIds = await _getWatchedIds();
    final dislikedIds = await _getDislikedIds();

    return watchedIds.contains(movieId) || dislikedIds.contains(movieId);
    // || lovedIds.contains(movieId) // favorites sonra eklenecek
  }

  // Film atlandı mı?
  Future<bool> isSkipped(int movieId) async {
    final skippedIds = await _getSkippedIds();
    return skippedIds.contains(movieId);
  }

  // Film beğenilmedi mi?
  Future<bool> isDisliked(int movieId) async {
    final dislikedIds = await _getDislikedIds();
    return dislikedIds.contains(movieId);
  }

  // Öneriler için izlenen film ID'leri
  Future<List<int>> getWatchedMovieIds() async {
    final watchedIds = await _getWatchedIds();
    final dislikedIds = await _getDislikedIds();

    return <int>{
      ...watchedIds,
      ...dislikedIds,
    }.toList();
  }
}
