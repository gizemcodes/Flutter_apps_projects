class Favorite {
  final int id;
  final String appName; // 'nbr', 'swipe', 'rebit'
  final int itemId; // eventId, movieId, itemId
  final String itemType; // 'event', 'movie', 'item'
  final DateTime createdAt;

  Favorite({
    required this.id,
    required this.appName,
    required this.itemId,
    required this.itemType,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'appName': appName,
      'itemId': itemId,
      'itemType': itemType,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Favorite.fromJson(Map<String, dynamic> json) {
    return Favorite(
      id: json['id'],
      appName: json['appName'],
      itemId: json['itemId'],
      itemType: json['itemType'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}
