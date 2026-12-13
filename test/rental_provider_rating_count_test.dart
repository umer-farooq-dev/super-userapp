import 'package:flutter_test/flutter_test.dart';
import 'package:sixam_mart/features/rental_module/vendor/domain/models/taxi_vendor_model.dart';

TaxiVendorModel vendor({dynamic ratings, dynamic ratingCount}) {
  return TaxiVendorModel.fromJson(<String, dynamic>{
    'id': 60, 'name': 'Best Ride', 'avg_rating': 4.1, 'ratings': ratings, 'rating_count': ratingCount,
  });
}

void main() {
  test('the star breakdown is counted when the provider sends no rating count', () {
    expect(vendor(ratings: <dynamic>[3, 5, 2, 0, 0], ratingCount: 0).ratingCount, 10);
  });

  test('a rating count the provider does send is kept', () {
    expect(vendor(ratings: <dynamic>[3, 5, 2, 0, 0], ratingCount: 7).ratingCount, 7);
  });

  test('a provider nobody has rated still counts none', () {
    expect(vendor(ratings: <dynamic>[0, 0, 0, 0, 0], ratingCount: 0).ratingCount, 0);
    expect(vendor(ratings: null, ratingCount: null).ratingCount, 0);
  });
}

// SUMMARY
// Checks how many ratings a rental provider reports: its star breakdown is counted when the API leaves the
// rating count at zero, a count it does send is kept, and a provider with no ratings reports none.
