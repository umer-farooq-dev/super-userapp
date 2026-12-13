import 'package:flutter_test/flutter_test.dart';
import 'package:sixam_mart/features/service_module/service_home/domain/models/verified_provider_model.dart';

void main() {
  final Map<String, dynamic> provider = {'id': 232, 'name': 'service', 'latitude': 52.41, 'longitude': 109.71, 'delivery_time': '12-23 min'};

  test('reads the list from `stores` (/stores/verified)', () {
    final model = VerifiedProviderModel.fromJson({'total_size': 2, 'limit': 10, 'offset': 1, 'stores': [provider]});
    expect(model.stores, hasLength(1));
    expect(model.totalSize, 2);
  });

  test('reads the list from `data`', () {
    expect(VerifiedProviderModel.fromJson({'data': [provider]}).stores, hasLength(1));
  });
}
