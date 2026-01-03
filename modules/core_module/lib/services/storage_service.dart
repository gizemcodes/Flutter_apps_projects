import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

class StorageService {
  final String dataPath;

  StorageService(this.dataPath);

  // Local dosya yolunu al
  Future<String> _getLocalFilePath(String fileName) async {
    final directory = await getApplicationDocumentsDirectory();
    return '${directory.path}/$fileName';
  }

  // JSON dosyasını oku (önce local, sonra assets)
  Future<List<dynamic>> readJsonFile(String fileName) async {
    try {
      // Önce local storage'dan oku
      final localPath = await _getLocalFilePath(fileName);
      final localFile = File(localPath);

      if (await localFile.exists()) {
        final contents = await localFile.readAsString();
        return json.decode(contents) as List<dynamic>;
      }

      // Local'de yoksa assets'ten oku
      final String response = await rootBundle.loadString(
        '$dataPath/$fileName',
      );
      final data = json.decode(response);
      return data as List<dynamic>;
    } catch (e) {
      // Dosya yoksa boş liste dön
      return [];
    }
  }

  // JSON dosyasına yaz (local storage'a)
  Future<void> writeJsonFile(String fileName, List<dynamic> data) async {
    try {
      final localPath = await _getLocalFilePath(fileName);
      final file = File(localPath);
      await file.writeAsString(json.encode(data), flush: true);
    } catch (e) {
      throw Exception('Dosya yazılamadı: $e');
    }
  }

  // Dosyayı sil
  Future<void> deleteJsonFile(String fileName) async {
    try {
      final localPath = await _getLocalFilePath(fileName);
      final file = File(localPath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      // Sessizce hata yut
    }
  }
}
