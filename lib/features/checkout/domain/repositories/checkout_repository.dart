import 'dart:developer';

import 'package:get/get_connect/connect.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sixam_mart/api/api_client.dart';
import 'package:sixam_mart/api/response_parser.dart';
import 'package:sixam_mart/features/checkout/domain/models/checkout_summary_body_model.dart';
import 'package:sixam_mart/features/checkout/domain/models/coverage_list_model.dart';
import 'package:sixam_mart/features/checkout/domain/models/place_order_body_model.dart';
import 'package:sixam_mart/features/checkout/domain/repositories/checkout_repository_interface.dart';
import 'package:sixam_mart/features/payment/domain/models/offline_method_model.dart';
import 'package:sixam_mart/util/app_constants.dart';


class CheckoutRepository implements CheckoutRepositoryInterface {
  final ApiClient apiClient;
  final SharedPreferences sharedPreferences;
  CheckoutRepository({ required this.apiClient, required this.sharedPreferences});

  @override
  Future<int> getDmTipMostTapped() async {
    int mostDmTipAmount = 0;
    Response response = await apiClient.getData(AppConstants.mostTipsUri);
    if (response.statusCode == 200) {
      // The server sends this as a number it may format either way — `10` or `10.0` —
      // and a double assigned straight into an int throws at runtime. Parsing through
      // double covers both, plus a numeric string.
      mostDmTipAmount = double.tryParse('${response.body['most_tips_amount']}')?.round() ?? 0;
    }
    return mostDmTipAmount;
  }

  @override
  Future<bool> saveSharedPrefDmTipIndex(String index) async {
    return await sharedPreferences.setString(AppConstants.dmTipIndex, index);
  }

  @override
  String getSharedPrefDmTipIndex() {
    return sharedPreferences.getString(AppConstants.dmTipIndex) ?? "";
  }

  @override
  Future<Response> getDistanceInMeter(LatLng originLatLng, LatLng destinationLatLng) async {
    return await apiClient.getData(
      '${AppConstants.distanceMatrixUri}?origin_lat=${originLatLng.latitude}&origin_lng=${originLatLng.longitude}'
          '&destination_lat=${destinationLatLng.latitude}&destination_lng=${destinationLatLng.longitude}&mode=WALK',
      handleError: false,
    );
  }

  @override
  Future<double> getExtraCharge(double? distance) async {
    double extraCharge = 0;
    Response response = await apiClient.getData('${AppConstants.vehicleChargeUri}?distance=$distance', handleError: false);
    if (response.statusCode == 200) {
      extraCharge = double.parse(response.body.toString());
    }
    return extraCharge;
  }



  @override
  Future<Response> placeOrder(PlaceOrderBodyModel orderBody, List<MultipartBody>? orderAttachment, List<String>? savedImages) async {
    Map<String, String> body = orderBody.toJson();
    log("order Attachment (key -> file): ${orderAttachment?.map((e) => '${e.key} -> ${e.file?.name}').toList()}");
    log("Order Body: $body");
    final String uri = orderBody.prescriptionOfferId != null ? AppConstants.placePrescriptionOrderUri : AppConstants.placeOrderUri;
    return await apiClient.postMultipartData(uri, body, orderAttachment ?? [], handleError: false);
  }

  @override
  Future add(value) {
    throw UnimplementedError();
  }

  @override
  Future delete(int? id) {
    throw UnimplementedError();
  }

  @override
  Future get(String? id) {
    throw UnimplementedError();
  }

  @override
  Future getList({int? offset}) async{
    return await _getOfflineMethodList();
  }

  Future<List<OfflineMethodModel>?> _getOfflineMethodList() async {
    List<OfflineMethodModel>? offlineMethodList;
    Response response = await apiClient.getData(AppConstants.offlineMethodListUri);
    if (response.statusCode == 200) {
      offlineMethodList = [];
      for (final dynamic method in ResponseParser.listOrEmpty(response.body)) {
        offlineMethodList.add(OfflineMethodModel.fromJson(method));
      }
    }
    return offlineMethodList;
  }

  @override
  Future update(Map<String, dynamic> body, int? id) {
    throw UnimplementedError();
  }

  @override
  Future<Response> getOrderTax(PlaceOrderBodyModel orderBody) async {
    final Map<String, dynamic> body = Map<String, dynamic>.of(orderBody.toJson());
    // toJson spells the ids as form keys for the multipart place call; this one is a JSON body, which needs a real array.
    body.removeWhere((String key, dynamic _) => key.startsWith('prescription_offer_item_ids['));
    if(orderBody.prescriptionOfferItemIds != null) {
      body['prescription_offer_item_ids'] = orderBody.prescriptionOfferItemIds;
    }
    return await apiClient.postData(AppConstants.getOrderTaxUri, body);
  }

  @override
  Future<Response> getCheckoutSummary(CheckoutSummaryBodyModel body) async {
    return await apiClient.postData(AppConstants.checkoutSummaryUri, body.toJson(), handleError: false);
  }

  @override
  Future<CoverageListModel?> getCoverageList({required int zoneId, int? moduleId}) async {
    final String moduleQuery = moduleId != null ? '&module_id=$moduleId' : '';
    final Response response = await apiClient.getData(
      '${AppConstants.deliveryChargeCoverageListUri}?zone_id=$zoneId$moduleQuery',
      handleError: false,
    );
    if (response.statusCode == 200 && response.body is Map) {
      return CoverageListModel.fromJson(Map<String, dynamic>.from(response.body as Map));
    }
    return null;
  }
}

// SUMMARY
// Checkout's server and local calls: most-tapped tips and the saved tip choice, distance, extra charge,
// placing an order with its attachments (or from a prescription offer), the tax and checkout quote, and the area or ZIP coverage list.
