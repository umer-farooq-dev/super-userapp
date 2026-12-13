import 'package:flutter_test/flutter_test.dart';
import 'package:sixam_mart/helper/date_converter.dart';

void main() {
  test('uses the right suffix for every kind of day', () {
    expect(DateConverter.ordinalDay(1), '1st');
    expect(DateConverter.ordinalDay(2), '2nd');
    expect(DateConverter.ordinalDay(3), '3rd');
    expect(DateConverter.ordinalDay(16), '16th');
    expect(DateConverter.ordinalDay(21), '21st');
    expect(DateConverter.ordinalDay(31), '31st');
  });

  test('11th to 13th are the exception', () {
    expect(DateConverter.ordinalDay(11), '11th');
    expect(DateConverter.ordinalDay(12), '12th');
    expect(DateConverter.ordinalDay(13), '13th');
  });
}

// SUMMARY
// Checks the ordinal suffix a day of the month gets, including the 11th to 13th exception.
