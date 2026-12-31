import 'package:flutter_test/flutter_test.dart';

import 'package:finserve/services/database_service.dart';

void main() {
  group('AppDatabaseException', () {
    test('exposes clear message in toString()', () {
      const exception = AppDatabaseException(
        'Failed to save calculation record.',
      );

      expect(exception.message, 'Failed to save calculation record.');
      expect(exception.toString(), 'Failed to save calculation record.');
    });
  });

  group('DatabaseService', () {
    test('wraps missing platform sqflite factory in AppDatabaseException', () async {
      await expectLater(
        DatabaseService.instance.getAllCalculations(),
        throwsA(isA<AppDatabaseException>()),
      );
    });
  });
}
