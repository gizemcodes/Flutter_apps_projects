class Event {
  final int id;
  final String title;
  final String location;
  final DateTime date;
  final String category;
  final double price;
  final int availableTickets;
  final String image;
  final String description;

  Event({
    required this.id,
    required this.title,
    required this.location,
    required this.date,
    required this.category,
    required this.price,
    required this.availableTickets,
    required this.image,
    required this.description,
  });

  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      id: json['id'],
      title: json['title'],
      location: json['location'],
      date: DateTime.parse(json['date']),
      category: json['category'],
      price: (json['price'] as num).toDouble(),
      availableTickets: json['availableTickets'],
      image: json['image'],
      description: json['description'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'location': location,
      'date': date.toIso8601String(),
      'category': category,
      'price': price,
      'availableTickets': availableTickets,
      'image': image,
      'description': description,
    };
  }
}
