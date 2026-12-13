import 'package:sixam_mart/common/enums/data_source_enum.dart';
import 'package:sixam_mart/features/item/domain/models/item_review_model.dart';
import 'package:sixam_mart/interfaces/repository_interface.dart';

abstract class ItemRepositoryInterface implements RepositoryInterface {
  @override
  Future getList({int? offset, String? type, bool isPopularItem = false, bool isReviewedItem = false, bool isFeaturedCategoryItems = false, bool isRecommendedItems = false,
    bool isDiscountedItems = false, DataSourceEnum? source,
    String? search, List<int>? categoryIds, List<String>? filter, int? rating, double? minPrice, double? maxPrice,
  });
  Future<ItemReviewModel?> getItemReviews({
    required int itemId,
    required int limit,
    required int offset,
  });
  @override
  Future get(String? id, {bool isCampaign = false});
}

// SUMMARY
// Contract for the shared item calls: the item lists, one item's details, and its reviews.
