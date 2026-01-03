class Recommendation {
  final int id;
  final String appName;
  final int userId;
  final int itemId; // movieId, eventId, productId
  final String itemType; // 'movie', 'event', 'item'
  final double score; // 0.0 - 1.0 (öneri puanı)
  final String reason; // Öneri sebebi
  final DateTime createdAt;

  Recommendation({
    required this.id,
    required this.appName,
    required this.userId,
    required this.itemId,
    required this.itemType,
    required this.score,
    required this.reason,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'appName': appName,
      'userId': userId,
      'itemId': itemId,
      'itemType': itemType,
      'score': score,
      'reason': reason,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Recommendation.fromJson(Map<String, dynamic> json) {
    return Recommendation(
      id: json['id'],
      appName: json['appName'],
      userId: json['userId'],
      itemId: json['itemId'],
      itemType: json['itemType'],
      score: json['score'],
      reason: json['reason'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}
