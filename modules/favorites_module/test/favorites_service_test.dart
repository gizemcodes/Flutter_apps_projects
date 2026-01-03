import 'package:flutter_test/flutter_test.dart';
import 'package:favorites_module/favorites_module.dart';

void main() {
  group('FavoritesService', () {
    test('module loads successfully', () {
      final service = FavoritesService('test');
      expect(service, isNotNull);
      expect(service.appName, equals('test'));
    });
  });
}
