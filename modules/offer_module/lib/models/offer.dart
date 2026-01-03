class Offer {
  final int id;
  final String appName;
  final int itemId;
  final int buyerId;
  final int sellerId;
  final double originalPrice;
  final double offeredPrice;
  final OfferStatus status;
  final String? message;
  final String? sellerResponse;
  final DateTime createdAt;
  final DateTime? respondedAt;

  Offer({
    required this.id,
    required this.appName,
    required this.itemId,
    required this.buyerId,
    required this.sellerId,
    required this.originalPrice,
    required this.offeredPrice,
    required this.status,
    this.message,
    this.sellerResponse,
    required this.createdAt,
    this.respondedAt,
  });

  double get discountPercentage {
    return ((originalPrice - offeredPrice) / originalPrice) * 100;
  }

  bool get isReasonable {
    return discountPercentage <= 30;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'appName': appName,
      'itemId': itemId,
      'buyerId': buyerId,
      'sellerId': sellerId,
      'originalPrice': originalPrice,
      'offeredPrice': offeredPrice,
      'status': status.toString().split('.').last,
      'message': message,
      'sellerResponse': sellerResponse,
      'createdAt': createdAt.toIso8601String(),
      'respondedAt': respondedAt?.toIso8601String(),
    };
  }

  factory Offer.fromJson(Map<String, dynamic> json) {
    return Offer(
      id: json['id'],
      appName: json['appName'],
      itemId: json['itemId'],
      buyerId: json['buyerId'],
      sellerId: json['sellerId'],
      originalPrice: json['originalPrice'],
      offeredPrice: json['offeredPrice'],
      status: OfferStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['status'],
      ),
      message: json['message'],
      sellerResponse: json['sellerResponse'],
      createdAt: DateTime.parse(json['createdAt']),
      respondedAt: json['respondedAt'] != null
          ? DateTime.parse(json['respondedAt'])
          : null,
    );
  }

  Offer copyWith({
    int? id,
    String? appName,
    int? itemId,
    int? buyerId,
    int? sellerId,
    double? originalPrice,
    double? offeredPrice,
    OfferStatus? status,
    String? message,
    String? sellerResponse,
    DateTime? createdAt,
    DateTime? respondedAt,
  }) {
    return Offer(
      id: id ?? this.id,
      appName: appName ?? this.appName,
      itemId: itemId ?? this.itemId,
      buyerId: buyerId ?? this.buyerId,
      sellerId: sellerId ?? this.sellerId,
      originalPrice: originalPrice ?? this.originalPrice,
      offeredPrice: offeredPrice ?? this.offeredPrice,
      status: status ?? this.status,
      message: message ?? this.message,
      sellerResponse: sellerResponse ?? this.sellerResponse,
      createdAt: createdAt ?? this.createdAt,
      respondedAt: respondedAt ?? this.respondedAt,
    );
  }
}

enum OfferStatus {
  pending,
  accepted,
  rejected,
  countered,
  expired,
}
