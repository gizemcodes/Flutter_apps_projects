class Ticket {
  final int id;
  final int eventId;
  final int userId;
  final int quantity;
  final double totalPrice;
  final DateTime purchaseDate;
  final String qrCode;

  Ticket({
    required this.id,
    required this.eventId,
    required this.userId,
    required this.quantity,
    required this.totalPrice,
    required this.purchaseDate,
    required this.qrCode,
  });

  factory Ticket.fromJson(Map<String, dynamic> json) {
    return Ticket(
      id: json['id'],
      eventId: json['eventId'],
      userId: json['userId'],
      quantity: json['quantity'],
      totalPrice: (json['totalPrice'] as num).toDouble(),
      purchaseDate: DateTime.parse(json['purchaseDate']),
      qrCode: json['qrCode'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'eventId': eventId,
      'userId': userId,
      'quantity': quantity,
      'totalPrice': totalPrice,
      'purchaseDate': purchaseDate.toIso8601String(),
      'qrCode': qrCode,
    };
  }
}
