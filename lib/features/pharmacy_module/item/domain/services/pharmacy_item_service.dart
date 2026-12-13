import 'package:get/get.dart';
import 'package:sixam_mart/api/api_checker.dart';
import 'package:sixam_mart/api/response_parser.dart';
import 'package:sixam_mart/common/enums/data_source_enum.dart';
import 'package:sixam_mart/features/item/domain/models/basic_medicine_model.dart';
import 'package:sixam_mart/features/item/domain/models/item_model.dart';
import 'package:sixam_mart/features/pharmacy_module/item/domain/models/common_condition_model.dart';
import 'package:sixam_mart/features/pharmacy_module/item/domain/repositories/pharmacy_item_repository_interface.dart';
import 'package:sixam_mart/features/pharmacy_module/item/domain/services/pharmacy_item_service_interface.dart';

class PharmacyItemService implements PharmacyItemServiceInterface {
  final PharmacyItemRepositoryInterface pharmacyItemRepositoryInterface;
  PharmacyItemService({required this.pharmacyItemRepositoryInterface});

  @override
  Future<BasicMedicineModel?> getBasicMedicine(DataSourceEnum source) async {
    return await pharmacyItemRepositoryInterface.getBasicMedicine(source);
  }

  @override
  Future<List<CommonConditionModel>?> getCommonConditions(DataSourceEnum source) async {
    return await pharmacyItemRepositoryInterface.getCommonConditions(source);
  }

  @override
  Future<List<Item>?> getConditionWiseItems(int conditionId, DataSourceEnum source) async {
    return await pharmacyItemRepositoryInterface.getConditionWiseItems(conditionId, source);
  }

  @override
  Future<String?> requestRestockNotification(int itemId, int storeId) async {
    final Response response = await pharmacyItemRepositoryInterface.requestRestockNotification(itemId, storeId);
    if(response.statusCode == 201) {
      return ResponseParser.valueOf(response, 'message')?.toString() ?? 'we_will_notify_you_when_available'.tr;
    }
    // Already asked for this medicine at this store, so it counts as done.
    if(response.statusCode == 409) {
      return response.statusText ?? 'we_will_notify_you_when_available'.tr;
    }
    ApiChecker.checkApi(response);
    return null;
  }

  @override
  Future<Set<(int, int)>?> getRestockRequests() async {
    final Response response = await pharmacyItemRepositoryInterface.getRestockRequests();
    if(response.statusCode != 200) {
      return null;
    }
    return {
      for(final dynamic request in ResponseParser.listOrEmpty(response.body))
        if(request is Map && request['store_id'] is int && request['item_id'] is int) (request['store_id'] as int, request['item_id'] as int),
    };
  }
}

// SUMMARY
// Logic for the pharmacy's medicine lists: hands back the basic (OTC) medicines, the common conditions and the
// medicines linked to one condition, from the server or the local cache. Sends a back-in-stock request and returns
// the message to show (also when it was already asked), and turns the open requests into store and item pairs.
