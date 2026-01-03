import 'package:flutter_test/flutter_test.dart';
import 'package:rating_module/rating_module.dart';

void main() {
  group('RatingService', () {
    test('service initializes successfully', () {
      final service = RatingService('test');
      expect(service, isNotNull);
      expect(service.appName, equals('test'));
    });

    test('rating model serialization works', () {
      final rating = Rating(
        id: 1,
        appName: 'test',
        itemId: 123,
        itemType: 'movie',
        userId: 1,
        score: 5,
        review: 'Great!',
        createdAt: DateTime(2025, 1, 1),
      );

      final json = rating.toJson();
      expect(json['id'], equals(1));
      expect(json['score'], equals(5));
      expect(json['review'], equals('Great!'));

      final fromJson = Rating.fromJson(json);
      expect(fromJson.id, equals(1));
      expect(fromJson.score, equals(5));
      expect(fromJson.review, equals('Great!'));
    });
  });
}
