import 'package:flutter_test/flutter_test.dart';
import 'package:sixam_mart/features/classifieds/domain/models/classified_model.dart';

void main() {
  test('ClassifiedCategoryModel parses dynamic attributes schema', () {
    final cat = ClassifiedCategoryModel.fromJson({
      'id': 5,
      'name': 'Used Cars',
      'slug': 'used-cars',
      'vertical_type': 'cars',
      'voice_prompt_key': 'category.cars',
      'attributes': [
        {
          'id': 1,
          'name': 'Fuel',
          'field_key': 'fuel',
          'field_type': 'select',
          'options_json': ['Petrol', 'Diesel'],
          'is_required': true,
        },
      ],
    });

    expect(cat.verticalType, 'cars');
    expect(cat.attributes.first.fieldKey, 'fuel');
    expect(cat.attributes.first.options, ['Petrol', 'Diesel']);
    expect(cat.attributes.first.isRequired, isTrue);
  });

  test('ClassifiedListingModel parses boosted, negotiable, and voice note URL', () {
    final listing = ClassifiedListingModel.fromJson({
      'id': 9,
      'user_id': 2,
      'classified_category_id': 5,
      'title': 'Toyota Corolla 2016',
      'price': 4500000,
      'is_negotiable': 1,
      'is_boosted': true,
      'voice_note_full_url': 'http://127.0.0.1:8000/storage/app/public/classifieds/voice/car.m4a',
      'attributes_json': {'fuel': 'Petrol'},
    });

    expect(listing.isNegotiable, isTrue);
    expect(listing.isBoosted, isTrue);
    expect(listing.price, 4500000);
    expect(listing.voiceNoteFullUrl, contains('car.m4a'));
  });
}
