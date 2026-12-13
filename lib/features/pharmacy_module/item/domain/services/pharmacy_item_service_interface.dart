import 'package:sixam_mart/common/enums/data_source_enum.dart';
import 'package:sixam_mart/features/item/domain/models/basic_medicine_model.dart';
import 'package:sixam_mart/features/item/domain/models/item_model.dart';
import 'package:sixam_mart/features/pharmacy_module/item/domain/models/common_condition_model.dart';

abstract class PharmacyItemServiceInterface {
  Future<BasicMedicineModel?> getBasicMedicine(DataSourceEnum source);
  Future<List<CommonConditionModel>?> getCommonConditions(DataSourceEnum source);
  Future<List<Item>?> getConditionWiseItems(int conditionId, DataSourceEnum source);
  Future<String?> requestRestockNotification(int itemId, int storeId);
  Future<Set<(int, int)>?> getRestockRequests();
}

// SUMMARY
// Contract for the pharmacy's medicine-list logic: basic (OTC) medicines, common conditions, and the
// medicines linked to one condition, and back-in-stock requests keyed by store and item.
