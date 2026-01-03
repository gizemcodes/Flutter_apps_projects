import 'package:flutter_test/flutter_test.dart';
import 'package:offer_module/offer_module.dart';

void main() {
  group('OfferService', () {
    test('service initializes successfully', () {
      final service = OfferService('test');
      expect(service, isNotNull);
      expect(service.appName, equals('test'));
    });
  });
}
