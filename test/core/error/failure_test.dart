import 'package:flutter_test/flutter_test.dart';
import 'package:meong/core/error/failure.dart';

void main() {
  group('Failure', () {
    test('toString menyertakan kode', () {
      expect(
        const Failure(FailureCode.network).toString(),
        'Failure(network)',
      );
    });
  });
}
