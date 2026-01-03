class Item {
  final int id;
  final String title;
  final String category;
  final double price;
  final String condition;
  final String location;
  final int sellerId;
  final List<String> images;
  final String description;
  final DateTime createdAt;

  Item({
    required this.id,
    required this.title,
    required this.category,
    required this.price,
    required this.condition,
    required this.location,
    required this.sellerId,
    required this.images,
    required this.description,
    required this.createdAt,
  });

  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      id: json['id'],
      title: json['title'],
      category: json['category'],
      price: (json['price'] as num).toDouble(),
      condition: json['condition'],
      location: json['location'],
      sellerId: json['sellerId'],
      images: List<String>.from(json['images']),
      description: json['description'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'price': price,
      'condition': condition,
      'location': location,
      'sellerId': sellerId,
      'images': images,
      'description': description,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
