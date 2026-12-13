import 'dart:convert';

import 'package:get/get.dart';
import 'package:sixam_mart/api/api_client.dart';
import 'package:sixam_mart/api/local_client.dart';
import 'package:sixam_mart/api/response_parser.dart';
import 'package:sixam_mart/common/enums/data_source_enum.dart';
import 'package:sixam_mart/features/item/domain/models/basic_medicine_model.dart';
import 'package:sixam_mart/features/item/domain/models/item_model.dart';
import 'package:sixam_mart/features/pharmacy_module/item/domain/models/common_condition_model.dart';
import 'package:sixam_mart/features/pharmacy_module/item/domain/repositories/pharmacy_item_repository_interface.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/util/app_constants.dart';

class PharmacyItemRepository implements PharmacyItemRepositoryInterface {
  final ApiClient apiClient;
  PharmacyItemRepository({required this.apiClient});

  @override
  Future<BasicMedicineModel?> getBasicMedicine(DataSourceEnum source) async {
    BasicMedicineModel? basicMedicineModel;
    String cacheId = '${AppConstants.basicMedicineUri}?offset=1&limit=50-${Get.find<SplashController>().module?.id??0}';

    switch(source) {

      case DataSourceEnum.client:
        Response response = await apiClient.getData('${AppConstants.basicMedicineUri}?offset=1&limit=50');
        if (response.statusCode == 200) {
          basicMedicineModel = BasicMedicineModel.fromJson(response.body);
          LocalClient.organize(DataSourceEnum.client, cacheId, response.bodyString ?? '', apiClient.getHeader());
        }

      case DataSourceEnum.local:
        String? cacheResponseData = await LocalClient.organize(DataSourceEnum.local, cacheId, null, null);
        if(cacheResponseData != null) {
          basicMedicineModel = BasicMedicineModel.fromJson(ResponseParser.payloadOf(jsonDecode(cacheResponseData)));
        }
    }
    return basicMedicineModel;
  }

  @override
  Future<List<CommonConditionModel>?> getCommonConditions(DataSourceEnum source) async {
    List<CommonConditionModel>? commonConditions;
    final String cacheId = '${AppConstants.commonConditionUri}-${Get.find<SplashController>().module?.id ?? 0}';

    switch(source) {
      case DataSourceEnum.client:
        final Response response = await apiClient.getData(AppConstants.commonConditionUri);
        if (response.statusCode == 200) {
          final List<dynamic> conditionsJson = ResponseParser.listOrEmpty(response.body);
          commonConditions = [];
          for (final dynamic condition in conditionsJson) {
            commonConditions.add(CommonConditionModel.fromJson(condition));
          }
          // Cache the extracted list, not the raw body, so the local branch below
          // decodes the same shape whichever response format the client branch saw.
          LocalClient.organize(DataSourceEnum.client, cacheId, jsonEncode(conditionsJson), apiClient.getHeader());
        }

      case DataSourceEnum.local:
        final String? cacheResponseData = await LocalClient.organize(DataSourceEnum.local, cacheId, null, null);
        if(cacheResponseData != null) {
          commonConditions = [];
          for(final dynamic condition in ResponseParser.listOrEmpty(jsonDecode(cacheResponseData))) {
            commonConditions.add(CommonConditionModel.fromJson(condition));
          }
        }
    }
    return commonConditions;
  }

  @override
  Future<List<Item>?> getConditionWiseItems(int conditionId, DataSourceEnum source) async {
    List<Item>? conditionWiseProduct;
    final String cacheId = '${AppConstants.conditionWiseItemUri}$conditionId?limit=15&offset=1-${Get.find<SplashController>().module?.id ?? 0}';

    switch(source) {
      case DataSourceEnum.client:
        final Response response = await apiClient.getData('${AppConstants.conditionWiseItemUri}$conditionId?limit=15&offset=1');
        if (response.statusCode == 200) {
          conditionWiseProduct = [];
          conditionWiseProduct.addAll(ItemModel.fromJson(response.body).items!);
          LocalClient.organize(DataSourceEnum.client, cacheId, response.bodyString ?? '', apiClient.getHeader());
        }

      case DataSourceEnum.local:
        final String? cacheResponseData = await LocalClient.organize(DataSourceEnum.local, cacheId, null, null);
        if(cacheResponseData != null) {
          conditionWiseProduct = [];
          conditionWiseProduct.addAll(ItemModel.fromJson(ResponseParser.payloadOf(jsonDecode(cacheResponseData))).items!);
        }
    }
    return conditionWiseProduct;
  }

  @override
  Future<Response> requestRestockNotification(int itemId, int storeId) async {
    // 409 means it was already requested, which the controller treats as done, so no generic error toast here.
    return await apiClient.postData(AppConstants.restockRequestsUri, {'item_id': itemId, 'store_id': storeId}, handleError: false);
  }

  @override
  Future<Response> getRestockRequests() async {
    return await apiClient.getData(AppConstants.restockRequestsUri);
  }
}

// SUMMARY
// Server and cache calls for the pharmacy's medicine lists: the first 50 basic (OTC) medicines, the common
// conditions, and the first 15 medicines linked to a condition, each cached per module for an instant first paint.
// Also asks to be told when a medicine is back in stock at a store, and lists those open requests.
