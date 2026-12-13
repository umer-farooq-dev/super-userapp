import 'package:flutter_test/flutter_test.dart';
import 'package:sixam_mart/features/monetization/domain/models/monetization_model.dart';

void main() {
  test('Monetization models parse Boost packages, Ads, and Seller KYC', () {
    final pkg = BoostPackageModel.fromJson({
      'id': 1,
      'name': '24h Top Boost',
      'duration_hours': 24,
      'price_xof': 1500,
      'priority_weight': 5,
    });
    expect(pkg.priceXof, 1500);
    expect(pkg.durationHours, 24);

    final ad = SponsoredVideoAdModel.fromJson({
      'id': 3,
      'title': 'Ouaga Motors',
      'video_url': 'https://cdn.example.com/ad.mp4',
      'target_city': 'Ouagadougou',
      'target_language': 'moore',
      'budget_xof': 10000,
    });
    expect(ad.targetCity, 'Ouagadougou');

    final kyc = SellerKycModel.fromJson({
      'id': 2,
      'business_name': 'Sankara Auto',
      'document_type': 'cnib',
      'document_number': 'B12345',
      'status': 'approved',
    });
    expect(kyc.isVerified, isTrue);
  });
}
