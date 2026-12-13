import 'package:get/get.dart';
import 'package:sixam_mart/api/api_client.dart';
import 'package:sixam_mart/features/monetization/domain/models/monetization_model.dart';
import 'package:sixam_mart/util/app_constants.dart';

class MonetizationController extends GetxController implements GetxService {
  final ApiClient apiClient;
  MonetizationController({required this.apiClient});

  List<BoostPackageModel> _packages = [];
  List<SponsoredVideoAdModel> _ads = [];
  SellerKycModel? _kyc;
  bool _isVerified = false;
  bool _isLoading = false;

  List<BoostPackageModel> get packages => _packages;
  List<SponsoredVideoAdModel> get ads => _ads;
  SellerKycModel? get kyc => _kyc;
  bool get isVerified => _isVerified;
  bool get isLoading => _isLoading;

  Future<void> loadPackages() async {
    _isLoading = true;
    update();
    final Response response = await apiClient.getData(AppConstants.boostPackagesUri);
    if (response.statusCode == 200 && response.body is Map) {
      final dynamic content = response.body['content'] ?? response.body;
      final dynamic list = content is Map ? content['packages'] : null;
      if (list is List) {
        _packages = list.whereType<Map<String, dynamic>>().map(BoostPackageModel.fromJson).toList();
      }
    }
    _isLoading = false;
    update();
  }

  Future<bool> purchaseBoost({
    required int packageId,
    required String targetType,
    required int targetId,
  }) async {
    _isLoading = true;
    update();
    final Response response = await apiClient.postData(AppConstants.boostOrderUri, {
      'boost_package_id': packageId,
      'target_type': targetType,
      'target_id': targetId,
    });
    _isLoading = false;
    update();
    return response.statusCode == 200;
  }

  Future<void> loadAds({String? city, String? language}) async {
    final List<String> params = [];
    if (city != null && city.isNotEmpty) params.add('city=${Uri.encodeComponent(city)}');
    if (language != null && language.isNotEmpty) params.add('language=$language');
    final String query = params.isEmpty ? '' : '?${params.join('&')}';
    final Response response = await apiClient.getData('${AppConstants.sponsoredAdsUri}$query');
    if (response.statusCode == 200 && response.body is Map) {
      final dynamic content = response.body['content'] ?? response.body;
      final dynamic list = content is Map ? content['ads'] : null;
      if (list is List) {
        _ads = list.whereType<Map<String, dynamic>>().map(SponsoredVideoAdModel.fromJson).toList();
      }
    }
    update();
  }

  Future<void> trackAdEvent(int adId, String event) async {
    await apiClient.postData('${AppConstants.sponsoredAdsUri}/$adId/track', {'event': event});
  }

  Future<void> loadKycStatus() async {
    final Response response = await apiClient.getData(AppConstants.kycStatusUri);
    if (response.statusCode == 200 && response.body is Map) {
      final dynamic content = response.body['content'] ?? response.body;
      if (content is Map) {
        _isVerified = content['is_verified'] == true;
        final dynamic raw = content['kyc'];
        _kyc = raw is Map<String, dynamic> ? SellerKycModel.fromJson(raw) : null;
      }
    }
    update();
  }

  Future<bool> submitKyc({
    required String documentType,
    required String documentNumber,
    String? businessName,
  }) async {
    _isLoading = true;
    update();
    final Response response = await apiClient.postData(AppConstants.kycSubmitUri, {
      'document_type': documentType,
      'document_number': documentNumber,
      'business_name': ?businessName,
    });
    if (response.statusCode == 200 && response.body is Map) {
      final dynamic content = response.body['content'] ?? response.body;
      final dynamic raw = content is Map ? content['kyc'] : null;
      if (raw is Map<String, dynamic>) {
        _kyc = SellerKycModel.fromJson(raw);
      }
    }
    _isLoading = false;
    update();
    return response.statusCode == 200;
  }
}
