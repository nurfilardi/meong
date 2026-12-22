import 'package:flutter_test/flutter_test.dart';
import 'package:meong/core/error/failure.dart';
import 'package:meong/core/error/result.dart';

void main() {
  group('Failure', () {
    test('toString menyertakan kode', () {
      expect(
        const Failure(FailureCode.network).toString(),
        'Failure(network)',
      );
    });

    test('Result Err menyimpan failure', () {
      const Result<int> result = Err<int>(Failure(FailureCode.unknown));
      expect(result, isA<Err<int>>());
      expect((result as Err<int>).failure.code, FailureCode.unknown);
    });
  });
}
