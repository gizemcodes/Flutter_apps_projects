class DateFormatter {
  static const List<String> _turkishMonths = [
    'Ocak',
    'Şubat',
    'Mart',
    'Nisan',
    'Mayıs',
    'Haziran',
    'Temmuz',
    'Ağustos',
    'Eylül',
    'Ekim',
    'Kasım',
    'Aralık',
  ];

  static const List<String> _turkishDays = [
    'Pazartesi',
    'Salı',
    'Çarşamba',
    'Perşembe',
    'Cuma',
    'Cumartesi',
    'Pazar',
  ];

  // "29 Aralık 2025, Pazar"
  static String toTurkishDate(DateTime date) {
    final day = date.day;
    final month = _turkishMonths[date.month - 1];
    final year = date.year;
    final weekday = _turkishDays[date.weekday - 1];

    return '$day $month $year, $weekday';
  }

  // "29 Aralık 2025"
  static String toShortTurkishDate(DateTime date) {
    final day = date.day;
    final month = _turkishMonths[date.month - 1];
    final year = date.year;

    return '$day $month $year';
  }

  // "29 Ara"
  static String toVeryShortDate(DateTime date) {
    final day = date.day;
    final month = _turkishMonths[date.month - 1].substring(0, 3);

    return '$day $month';
  }

  // "14:30"
  static String toTime(DateTime date) {
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  // "29 Aralık 2025, 14:30"
  static String toFullDateTime(DateTime date) {
    return '${toShortTurkishDate(date)}, ${toTime(date)}';
  }

  // "2 saat önce", "3 gün önce", "geçen hafta"
  static String toRelativeTime(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inSeconds < 60) {
      return 'az önce';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} dakika önce';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} saat önce';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} gün önce';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return weeks == 1 ? 'geçen hafta' : '$weeks hafta önce';
    } else if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return months == 1 ? 'geçen ay' : '$months ay önce';
    } else {
      final years = (difference.inDays / 365).floor();
      return years == 1 ? 'geçen yıl' : '$years yıl önce';
    }
  }

  // Future tarihler için: "2 gün sonra", "3 hafta sonra"
  static String toFutureRelativeTime(DateTime date) {
    final now = DateTime.now();
    final difference = date.difference(now);

    if (difference.isNegative) {
      return 'geçmiş';
    }

    if (difference.inSeconds < 60) {
      return 'az sonra';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} dakika sonra';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} saat sonra';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} gün sonra';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return '$weeks hafta sonra';
    } else if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return '$months ay sonra';
    } else {
      final years = (difference.inDays / 365).floor();
      return '$years yıl sonra';
    }
  }
}
