import 'package:flutter_test/flutter_test.dart';
import 'package:sixam_mart/helper/distance_converter.dart';

void main() {
  test('a distance shows the decimals the platform is set to', () {
    expect(DistanceConverter.numberWith(123.497, 3), '123.497');
    expect(DistanceConverter.numberWith(123.497, 2), '123.50');
    expect(DistanceConverter.numberWith(123.497, 1), '123.5');
    expect(DistanceConverter.numberWith(123.497, 0), '123');
  });

  test('a whole distance keeps the configured decimals, like a price does', () {
    expect(DistanceConverter.numberWith(40, 2), '40.00');
  });
}

// SUMMARY
// Checks a rental distance is written with as many decimals as the platform is set to show, so it follows the same
// setting as the prices.
