class CacheManager {
  static final CacheManager _instance = CacheManager._internal();
  factory CacheManager() => _instance;
  CacheManager._internal();

  final Map<String, CacheEntry> _cache = {};

  // Cache'e veri ekle
  void set<T>(String key, T value, {Duration? ttl}) {
    _cache[key] = CacheEntry(
      value: value,
      expiry: ttl != null ? DateTime.now().add(ttl) : null,
    );
  }

  // Cache'den veri al
  T? get<T>(String key) {
    final entry = _cache[key];

    if (entry == null) return null;

    // Süresi dolmuş mu?
    if (entry.expiry != null && DateTime.now().isAfter(entry.expiry!)) {
      _cache.remove(key);
      return null;
    }

    return entry.value as T?;
  }

  // Belirli bir key'i sil
  void remove(String key) {
    _cache.remove(key);
  }

  // Tüm cache'i temizle
  void clear() {
    _cache.clear();
  }

  // Belirli bir pattern'e uyan key'leri temizle
  void clearPattern(String pattern) {
    _cache.removeWhere((key, value) => key.contains(pattern));
  }

  // Cache'de var mı kontrol et
  bool has(String key) {
    final entry = _cache[key];

    if (entry == null) return false;

    // Süresi dolmuş mu?
    if (entry.expiry != null && DateTime.now().isAfter(entry.expiry!)) {
      _cache.remove(key);
      return false;
    }

    return true;
  }

  // Cache boyutunu al
  int get size => _cache.length;

  // Süresi dolmuş entry'leri temizle
  void cleanExpired() {
    final now = DateTime.now();
    _cache.removeWhere((key, entry) {
      return entry.expiry != null && now.isAfter(entry.expiry!);
    });
  }
}

class CacheEntry {
  final dynamic value;
  final DateTime? expiry;

  CacheEntry({required this.value, this.expiry});
}
