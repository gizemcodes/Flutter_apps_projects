import 'dart:io';
import 'package:flutter/foundation.dart'; // kDebugMode için

class ErrorHandler {
  // Kullanıcıya gösterilecek mesaj
  static String getUserMessage(dynamic error) {
    if (error is SocketException) {
      return 'İnternet bağlantınızı kontrol edin';
    }

    if (error is FormatException) {
      return 'Veri formatı hatalı';
    }

    if (error is Exception) {
      final message = error.toString().replaceAll('Exception: ', '');
      return message;
    }

    return 'Bir hata oluştu. Lütfen tekrar deneyin.';
  }

  // Developer için log (sadece debug modda)
  static void logError(
    dynamic error,
    StackTrace? stackTrace, {
    String? context,
  }) {
    // Sadece debug modda log bas
    if (kDebugMode) {
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      debugPrint('❌ HATA: ${context ?? 'Bilinmeyen Kaynak'}');
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      debugPrint('Hata: $error');
      if (stackTrace != null) {
        debugPrint('Stack Trace:');
        debugPrint(stackTrace.toString());
      }
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    }
  }

  // Hata tipini belirle
  static ErrorType getErrorType(dynamic error) {
    if (error is SocketException) {
      return ErrorType.network;
    }

    if (error is FormatException) {
      return ErrorType.format;
    }

    if (error.toString().contains('şifre') ||
        error.toString().contains('e-posta')) {
      return ErrorType.authentication;
    }

    if (error.toString().contains('bulunamadı')) {
      return ErrorType.notFound;
    }

    if (error.toString().contains('yetki') ||
        error.toString().contains('izin')) {
      return ErrorType.permission;
    }

    return ErrorType.unknown;
  }

  // Hata tipine göre ikon döndür
  static String getErrorIcon(ErrorType type) {
    switch (type) {
      case ErrorType.network:
        return '🌐';
      case ErrorType.authentication:
        return '🔒';
      case ErrorType.notFound:
        return '🔍';
      case ErrorType.permission:
        return '⛔';
      case ErrorType.format:
        return '📄';
      case ErrorType.unknown:
        return '❌';
    }
  }

  // Hata tipine göre renk döndür (hex string)
  static String getErrorColor(ErrorType type) {
    switch (type) {
      case ErrorType.network:
        return '#FF9800'; // Orange
      case ErrorType.authentication:
        return '#F44336'; // Red
      case ErrorType.notFound:
        return '#2196F3'; // Blue
      case ErrorType.permission:
        return '#9C27B0'; // Purple
      case ErrorType.format:
        return '#FFC107'; // Amber
      case ErrorType.unknown:
        return '#757575'; // Grey
    }
  }
}

enum ErrorType {
  network,
  authentication,
  notFound,
  permission,
  format,
  unknown,
}
