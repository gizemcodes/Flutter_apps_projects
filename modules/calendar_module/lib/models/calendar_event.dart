class CalendarEvent {
  final int id;
  final String appName;
  final int userId;
  final int eventId; // Bağlı olduğu etkinlik/film/ürün ID'si
  final String eventType; // 'event', 'movie', 'item'
  final String title;
  final String description;
  final DateTime eventDate;
  final DateTime? reminderDate; // Hatırlatma zamanı
  final String location;
  final bool isCompleted;
  final DateTime createdAt;

  CalendarEvent({
    required this.id,
    required this.appName,
    required this.userId,
    required this.eventId,
    required this.eventType,
    required this.title,
    required this.description,
    required this.eventDate,
    this.reminderDate,
    required this.location,
    this.isCompleted = false,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'appName': appName,
      'userId': userId,
      'eventId': eventId,
      'eventType': eventType,
      'title': title,
      'description': description,
      'eventDate': eventDate.toIso8601String(),
      'reminderDate': reminderDate?.toIso8601String(),
      'location': location,
      'isCompleted': isCompleted,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory CalendarEvent.fromJson(Map<String, dynamic> json) {
    return CalendarEvent(
      id: json['id'],
      appName: json['appName'],
      userId: json['userId'],
      eventId: json['eventId'],
      eventType: json['eventType'],
      title: json['title'],
      description: json['description'],
      eventDate: DateTime.parse(json['eventDate']),
      reminderDate: json['reminderDate'] != null
          ? DateTime.parse(json['reminderDate'])
          : null,
      location: json['location'],
      isCompleted: json['isCompleted'] ?? false,
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  CalendarEvent copyWith({
    int? id,
    String? appName,
    int? userId,
    int? eventId,
    String? eventType,
    String? title,
    String? description,
    DateTime? eventDate,
    DateTime? reminderDate,
    String? location,
    bool? isCompleted,
    DateTime? createdAt,
  }) {
    return CalendarEvent(
      id: id ?? this.id,
      appName: appName ?? this.appName,
      userId: userId ?? this.userId,
      eventId: eventId ?? this.eventId,
      eventType: eventType ?? this.eventType,
      title: title ?? this.title,
      description: description ?? this.description,
      eventDate: eventDate ?? this.eventDate,
      reminderDate: reminderDate ?? this.reminderDate,
      location: location ?? this.location,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
