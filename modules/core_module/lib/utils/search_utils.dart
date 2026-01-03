class SearchUtils {
  // Türkçe karakterleri normalize et
  static String _normalizeTurkish(String text) {
    return text
        .toLowerCase()
        .replaceAll('ç', 'c')
        .replaceAll('ğ', 'g')
        .replaceAll('ı', 'i')
        .replaceAll('ö', 'o')
        .replaceAll('ş', 's')
        .replaceAll('ü', 'u');
  }

  // Liste içinde arama yap
  static List<T> searchList<T>({
    required List<T> items,
    required String query,
    required List<String Function(T)> getSearchFields,
  }) {
    if (query.isEmpty) return items;

    final normalizedQuery = _normalizeTurkish(query);

    return items.where((item) {
      // Her field'ı kontrol et
      for (var getField in getSearchFields) {
        final fieldValue = _normalizeTurkish(getField(item));
        if (fieldValue.contains(normalizedQuery)) {
          return true;
        }
      }
      return false;
    }).toList();
  }

  // Fiyat/puan aralığına göre filtrele
  static List<T> filterByRange<T>({
    required List<T> items,
    required double min,
    required double max,
    required double Function(T) getValue,
  }) {
    return items.where((item) {
      final value = getValue(item);
      return value >= min && value <= max;
    }).toList();
  }

  // Tarihe göre filtrele
  static List<T> filterByDateRange<T>({
    required List<T> items,
    DateTime? startDate,
    DateTime? endDate,
    required DateTime Function(T) getDate,
  }) {
    return items.where((item) {
      final date = getDate(item);

      if (startDate != null && date.isBefore(startDate)) {
        return false;
      }

      if (endDate != null && date.isAfter(endDate)) {
        return false;
      }

      return true;
    }).toList();
  }

  // Kategoriye göre filtrele
  static List<T> filterByCategory<T>({
    required List<T> items,
    required String category,
    required String Function(T) getCategory,
  }) {
    if (category == 'Tümü' || category.isEmpty) return items;

    return items.where((item) => getCategory(item) == category).toList();
  }
}
