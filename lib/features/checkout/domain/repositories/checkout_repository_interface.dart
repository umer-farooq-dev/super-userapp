import 'package:sixam_mart/features/checkout/domain/models/checkout_summary_body_model.dart';
import 'package:sixam_mart/features/checkout/domain/models/coverage_list_model.dart';
import 'package:get/get_connect/http/src/response/response.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sixam_mart/api/api_client.dart';
import 'package:sixam_mart/features/checkout/domain/models/place_order_body_model.dart';
import 'package:sixam_mart/interfaces/repository_interface.dart';

abstract class CheckoutRepositoryInterface extends RepositoryInterface {
  Future<int> getDmTipMostTapped();
  String getSharedPrefDmTipIndex();
  Future<bool> saveSharedPrefDmTipIndex(String index);
  Future<Response> getDistanceInMeter(LatLng originLatLng, LatLng destinationLatLng);
  Future<double> getExtraCharge(double? distance);
  Future<Response> placeOrder(PlaceOrderBodyModel orderBody, List<MultipartBody>? orderAttachment, List<String>? savedImages);
  Future<Response> getOrderTax(PlaceOrderBodyModel placeOrderBody);
  Future<Response> getCheckoutSummary(CheckoutSummaryBodyModel body);
  Future<CoverageListModel?> getCoverageList({required int zoneId, int? moduleId});
}

// SUMMARY
// Contract for checkout's server and local calls: most-tapped tips and the saved tip choice, distance, extra
// charge, placing an order, the tax and checkout quote, and the area or ZIP coverage list.
