import 'package:get/get_connect/http/src/response/response.dart';
import 'package:sixam_mart/common/enums/data_source_enum.dart';
import 'package:sixam_mart/features/item/domain/models/basic_medicine_model.dart';
import 'package:sixam_mart/features/item/domain/models/item_model.dart';
import 'package:sixam_mart/features/pharmacy_module/item/domain/models/common_condition_model.dart';

abstract class PharmacyItemRepositoryInterface {
  Future<BasicMedicineModel?> getBasicMedicine(DataSourceEnum source);
  Future<List<CommonConditionModel>?> getCommonConditions(DataSourceEnum source);
  Future<List<Item>?> getConditionWiseItems(int conditionId, DataSourceEnum source);
  Future<Response> requestRestockNotification(int itemId, int storeId);
  Future<Response> getRestockRequests();
}

// SUMMARY
// Contract for the pharmacy's medicine lists: the basic (OTC) medicines, the common conditions, and the
// medicines linked to one condition, each from the server or the local cache, and the customer's back-in-stock requests.
