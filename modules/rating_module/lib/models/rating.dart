class Rating {
  final int id;
  final String appName; // 'nbr', 'swipe', 'rebit'
  final int itemId; // eventId, movieId, itemId
  final String itemType; // 'event', 'movie', 'item'
  final int userId;
  final int score; // 1-5 yıldız
  final String? review; // İsteğe bağlı yorum
  final DateTime createdAt;

  Rating({
    required this.id,
    required this.appName,
    required this.itemId,
    required this.itemType,
    required this.userId,
    required this.score,
    this.review,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'appName': appName,
      'itemId': itemId,
      'itemType': itemType,
      'userId': userId,
      'score': score,
      'review': review,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Rating.fromJson(Map<String, dynamic> json) {
    return Rating(
      id: json['id'],
      appName: json['appName'],
      itemId: json['itemId'],
      itemType: json['itemType'],
      userId: json['userId'],
      score: json['score'],
      review: json['review'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}
