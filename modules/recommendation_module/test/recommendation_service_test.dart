import 'package:flutter_test/flutter_test.dart';
import 'package:recommendation_module/recommendation_module.dart';

void main() {
  group('RecommendationService', () {
    test('service initializes successfully', () {
      final service = RecommendationService('test');
      expect(service, isNotNull);
      expect(service.appName, equals('test'));
    });
  });
}
