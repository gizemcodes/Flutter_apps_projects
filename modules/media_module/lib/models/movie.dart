class Movie {
  final int id;
  final String title;
  final String director;
  final int year;
  final String genre;
  final double rating;
  final String poster;
  final String description;

  Movie({
    required this.id,
    required this.title,
    required this.director,
    required this.year,
    required this.genre,
    required this.rating,
    required this.poster,
    required this.description,
  });

  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      id: json['id'],
      title: json['title'],
      director: json['director'],
      year: json['year'],
      genre: json['genre'],
      rating: (json['rating'] as num).toDouble(),
      poster: json['poster'],
      description: json['description'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'director': director,
      'year': year,
      'genre': genre,
      'rating': rating,
      'poster': poster,
      'description': description,
    };
  }
}
