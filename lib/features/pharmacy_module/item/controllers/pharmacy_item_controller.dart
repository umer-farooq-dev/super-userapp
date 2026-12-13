import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_snackbar.dart';
import 'package:sixam_mart/common/enums/data_source_enum.dart';
import 'package:sixam_mart/features/item/domain/models/basic_medicine_model.dart';
import 'package:sixam_mart/features/item/domain/models/item_model.dart';
import 'package:sixam_mart/features/pharmacy_module/item/domain/models/common_condition_model.dart';
import 'package:sixam_mart/features/pharmacy_module/item/domain/services/pharmacy_item_service_interface.dart';

class PharmacyItemController extends GetxController implements GetxService {
  final PharmacyItemServiceInterface pharmacyItemServiceInterface;
  PharmacyItemController({required this.pharmacyItemServiceInterface});

  BasicMedicineModel? _basicMedicineModel;
  BasicMedicineModel? get basicMedicineModel => _basicMedicineModel;

  List<CommonConditionModel>? _commonConditions;
  List<CommonConditionModel>? get commonConditions => _commonConditions;

  bool _isCommonConditionsLoading = false;

  int _selectedCommonCondition = 0;
  int get selectedCommonCondition => _selectedCommonCondition;

  List<Item>? _conditionWiseProduct;
  List<Item>? get conditionWiseProduct => _conditionWiseProduct;

  // Store id and item id of each medicine the customer asked to hear about when it is back in stock.
  Set<(int, int)> _restockRequests = {};

  bool _isRequestingRestock = false;
  bool get isRequestingRestock => _isRequestingRestock;

  bool isRestockRequested(int? storeId, int? itemId) => _restockRequests.contains((storeId, itemId));

  void clearConditions() {
    _commonConditions = null;
    _conditionWiseProduct = null;
    _selectedCommonCondition = 0;
  }

  void selectCommonCondition(int index) {
    _selectedCommonCondition = index;
    _conditionWiseProduct = null;
    update();
    getConditionsWiseItem(_commonConditions![index].id!, false);
  }

  Future<void> getBasicMedicine(bool reload, bool notify, {
    DataSourceEnum dataSource = DataSourceEnum.local, bool fromRecall = false,
  }) async {
    if (reload) {
      _basicMedicineModel = null;
    }
    if (notify) {
      update();
    }
    if (_basicMedicineModel == null || reload || fromRecall) {
      if (dataSource == DataSourceEnum.local) {
        _basicMedicineModel = await pharmacyItemServiceInterface.getBasicMedicine(DataSourceEnum.local);
        update();
        getBasicMedicine(false, notify, fromRecall: true, dataSource: DataSourceEnum.client);
      } else {
        _basicMedicineModel = await pharmacyItemServiceInterface.getBasicMedicine(DataSourceEnum.client);
        update();
      }
    }
  }

  Future<void> getConditionsWiseItem(int id, bool notify, {
    DataSourceEnum dataSource = DataSourceEnum.local, bool fromRecall = false,
  }) async {
    if (notify && !fromRecall) {
      _conditionWiseProduct = null;
      update();
    }
    if (dataSource == DataSourceEnum.local) {
      final List<Item>? cached = await pharmacyItemServiceInterface.getConditionWiseItems(id, DataSourceEnum.local);
      _prepareConditionWiseProduct(cached);
      await getConditionsWiseItem(id, notify, dataSource: DataSourceEnum.client, fromRecall: true);
    } else {
      final List<Item>? fresh = await pharmacyItemServiceInterface.getConditionWiseItems(id, DataSourceEnum.client);
      _prepareConditionWiseProduct(fresh);
    }
  }

  void _prepareConditionWiseProduct(List<Item>? items) {
    if (items != null) {
      _conditionWiseProduct = [];
      _conditionWiseProduct!.addAll(items);
    }
    update();
  }

  Future<void> getCommonConditions(bool notify, {
    DataSourceEnum dataSource = DataSourceEnum.local, bool fromRecall = false,
  }) async {
    if (_isCommonConditionsLoading && !fromRecall) return;
    _isCommonConditionsLoading = true;

    if (dataSource == DataSourceEnum.local) {
      final List<CommonConditionModel>? cached = await pharmacyItemServiceInterface.getCommonConditions(DataSourceEnum.local);
      _prepareCommonConditions(cached);
      _isCommonConditionsLoading = false;
      await getCommonConditions(notify, dataSource: DataSourceEnum.client, fromRecall: true);
    } else {
      final List<CommonConditionModel>? fresh = await pharmacyItemServiceInterface.getCommonConditions(DataSourceEnum.client);
      _prepareCommonConditions(fresh);
      _isCommonConditionsLoading = false;
      if (_commonConditions != null && _commonConditions!.isNotEmpty && _conditionWiseProduct == null) {
        await getConditionsWiseItem(_commonConditions![_selectedCommonCondition].id!, false);
      }
    }
  }

  void _prepareCommonConditions(List<CommonConditionModel>? conditions) {
    if (conditions != null) {
      _commonConditions = [];
      _commonConditions!.addAll(conditions);
    }
    update();
  }

  Future<void> getRestockRequests() async {
    final Set<(int, int)>? requests = await pharmacyItemServiceInterface.getRestockRequests();
    if(requests != null) {
      _restockRequests = requests;
      update();
    }
  }

  Future<void> requestRestockNotification(int itemId, int storeId) async {
    _isRequestingRestock = true;
    update();
    final String? message = await pharmacyItemServiceInterface.requestRestockNotification(itemId, storeId);
    _isRequestingRestock = false;
    if(message != null) {
      _restockRequests.add((storeId, itemId));
      showCustomSnackBar(message, isError: false);
    }
    update();
  }
}

// SUMMARY
// Holds the pharmacy's medicine lists: the basic (OTC) medicines, the common conditions with the selected one, and
// the medicines for that condition. Each shows the cached copy first, then refreshes from the server; the condition
// lists are cleared when the module changes. Also keeps which medicines the customer asked to hear about when back
// in stock at a store, and sends a new such request.
