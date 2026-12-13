import 'dart:convert';
import 'package:get/get.dart';
import 'package:sixam_mart/api/api_client.dart';
import 'package:sixam_mart/features/classifieds/domain/models/classified_model.dart';
import 'package:sixam_mart/util/app_constants.dart';

class ClassifiedsController extends GetxController implements GetxService {
  final ApiClient apiClient;
  ClassifiedsController({required this.apiClient});

  List<ClassifiedCategoryModel> _categories = [];
  List<ClassifiedListingModel> _listings = [];
  List<ClassifiedListingModel> _myListings = [];
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _selectedVertical;
  int? _selectedCategoryId;

  List<ClassifiedCategoryModel> get categories => _categories;
  List<ClassifiedListingModel> get listings => _listings;
  List<ClassifiedListingModel> get myListings => _myListings;
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get selectedVertical => _selectedVertical;
  int? get selectedCategoryId => _selectedCategoryId;

  Future<void> loadCategories({String? verticalType}) async {
    String uri = AppConstants.classifiedCategoriesUri;
    if (verticalType != null && verticalType.isNotEmpty) {
      uri = '$uri?vertical_type=$verticalType';
    }
    final Response response = await apiClient.getData(uri);
    if (response.statusCode == 200 && response.body is Map) {
      final dynamic content = response.body['content'] ?? response.body;
      final dynamic list = content is Map ? content['categories'] : null;
      if (list is List) {
        _categories = list
            .whereType<Map<String, dynamic>>()
            .map(ClassifiedCategoryModel.fromJson)
            .toList();
      }
    }
    update();
  }

  Future<void> loadListings({
    String? verticalType,
    int? categoryId,
    String? search,
    bool? onlyNegotiable,
  }) async {
    _isLoading = true;
    _selectedVertical = verticalType;
    _selectedCategoryId = categoryId;
    update();

    final List<String> params = [];
    if (verticalType != null && verticalType.isNotEmpty) params.add('vertical_type=$verticalType');
    if (categoryId != null) params.add('category_id=$categoryId');
    if (search != null && search.trim().isNotEmpty) params.add('search=${Uri.encodeComponent(search.trim())}');
    if (onlyNegotiable == true) params.add('is_negotiable=1');

    final String query = params.isEmpty ? '' : '?${params.join('&')}';
    final Response response = await apiClient.getData('${AppConstants.classifiedListingsUri}$query');
    if (response.statusCode == 200 && response.body is Map) {
      final dynamic content = response.body['content'] ?? response.body;
      final dynamic list = content is Map ? content['listings'] : null;
      if (list is List) {
        _listings = list
            .whereType<Map<String, dynamic>>()
            .map(ClassifiedListingModel.fromJson)
            .toList();
      }
    }

    _isLoading = false;
    update();
  }

  Future<void> loadMyListings() async {
    final Response response = await apiClient.getData(AppConstants.myClassifiedListingsUri);
    if (response.statusCode == 200 && response.body is Map) {
      final dynamic content = response.body['content'] ?? response.body;
      final dynamic list = content is Map ? content['listings'] : null;
      if (list is List) {
        _myListings = list
            .whereType<Map<String, dynamic>>()
            .map(ClassifiedListingModel.fromJson)
            .toList();
      }
    }
    update();
  }

  Future<bool> createListing({
    required int categoryId,
    required String title,
    required double price,
    required bool isNegotiable,
    required String condition,
    String? description,
    String? addressText,
    Map<String, dynamic>? attributes,
    List<MultipartBody> files = const [],
  }) async {
    _isSubmitting = true;
    update();

    final Map<String, String> body = {
      'classified_category_id': categoryId.toString(),
      'title': title,
      'price': price.toString(),
      'is_negotiable': isNegotiable ? '1' : '0',
      'condition': condition,
      if (description != null && description.isNotEmpty) 'description': description,
      if (addressText != null && addressText.isNotEmpty) 'address_text': addressText,
      if (attributes != null && attributes.isNotEmpty) 'attributes': jsonEncode(attributes),
    };

    final Response response = files.isEmpty
        ? await apiClient.postData(AppConstants.classifiedListingsUri, body)
        : await apiClient.postMultipartData(AppConstants.classifiedListingsUri, body, files);

    _isSubmitting = false;
    update();
    if (response.statusCode == 200) {
      await loadListings(verticalType: _selectedVertical, categoryId: _selectedCategoryId);
      return true;
    }
    return false;
  }
}
