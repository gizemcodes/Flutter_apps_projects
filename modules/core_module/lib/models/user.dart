class User {
  final int id;
  final String email;
  final String password;
  final String name;
  final String? bio;
  final String? avatar;
  final DateTime createdAt;

  User({
    required this.id,
    required this.email,
    required this.password,
    required this.name,
    this.bio,
    this.avatar,
    required this.createdAt,
  });

  // JSON'dan User oluştur
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      email: json['email'],
      password: json['password'],
      name: json['name'],
      bio: json['bio'],
      avatar: json['avatar'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  // User'ı JSON'a çevir
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'password': password,
      'name': name,
      'bio': bio,
      'avatar': avatar,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // Güncelleme için
  User copyWith({String? name, String? bio, String? avatar}) {
    return User(
      id: id,
      email: email,
      password: password,
      name: name ?? this.name,
      bio: bio ?? this.bio,
      avatar: avatar ?? this.avatar,
      createdAt: createdAt,
    );
  }
}
