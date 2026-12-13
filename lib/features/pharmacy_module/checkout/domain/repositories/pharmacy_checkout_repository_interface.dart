import 'package:get/get_connect/http/src/response/response.dart';
import 'package:sixam_mart/api/api_client.dart';
import 'package:sixam_mart/features/pharmacy_module/checkout/domain/models/saved_prescription_model.dart';

abstract class PharmacyCheckoutRepositoryInterface {
  Future<Response> sendPrescriptionRequest(Map<String, String> body, List<MultipartBody> images);
  Future<List<SavedPrescriptionModel>?> getSavedPrescriptionImages();
  Future<Response> storeSavedPrescriptionImages(List<MultipartBody> images);
  Future<Response> deleteSavedPrescriptionImages();
}

// SUMMARY
// Contract for the pharmacy checkout's server calls: sending a prescription request, and listing,
// adding to and clearing the customer's saved prescription library.
