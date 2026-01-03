import 'package:flutter_test/flutter_test.dart';
import 'package:calendar_module/calendar_module.dart';

void main() {
  group('CalendarService', () {
    test('service initializes successfully', () {
      final service = CalendarService('test');
      expect(service, isNotNull);
      expect(service.appName, equals('test'));
    });
  });
}
