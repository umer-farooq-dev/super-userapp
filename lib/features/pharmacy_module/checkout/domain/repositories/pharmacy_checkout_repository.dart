import 'dart:developer';

import 'package:get/get_connect/http/src/response/response.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:sixam_mart/api/api_client.dart';
import 'package:sixam_mart/api/response_parser.dart';
import 'package:sixam_mart/common/widgets/custom_snackbar.dart';
import 'package:sixam_mart/features/pharmacy_module/checkout/domain/models/saved_prescription_model.dart';
import 'package:sixam_mart/features/pharmacy_module/checkout/domain/repositories/pharmacy_checkout_repository_interface.dart';
import 'package:sixam_mart/util/app_constants.dart';

class PharmacyCheckoutRepository implements PharmacyCheckoutRepositoryInterface {
  final ApiClient apiClient;
  PharmacyCheckoutRepository({required this.apiClient});

  @override
  Future<Response> sendPrescriptionRequest(Map<String, String> body, List<MultipartBody> images) async {
    return await apiClient.postMultipartData(AppConstants.prescriptionRequestsUri, body, images);
  }

  @override
  Future<List<SavedPrescriptionModel>?> getSavedPrescriptionImages() async {
    Response response = await apiClient.getData(AppConstants.savedFilesUri, handleError: false);
    if (response.statusCode != 200) {
      return null;
    }

    // ApiClient unwraps the envelope to `content` before this point, so the list arrives
    // either still under `saved_files` or as the bare list itself. listOf() takes both —
    // and, unlike naming the key directly, does not throw when the body is a list.
    final List<dynamic>? rawFiles = ResponseParser.listOf(response.body, legacyKey: 'saved_files');
    if (rawFiles == null) {
      log('saved-files: 200 but no list in body -> ${response.body}');
      return null;
    }

    final List<SavedPrescriptionModel> savedFiles = [];
    for (final savedFile in rawFiles) {
      if (savedFile is Map) {
        savedFiles.add(SavedPrescriptionModel.fromJson(Map<String, dynamic>.from(savedFile)));
      }
    }
    return savedFiles;
  }

  @override
  Future<Response> storeSavedPrescriptionImages(List<MultipartBody> images) async {
    final response = await apiClient.postMultipartData(AppConstants.storeSavedFilesUri, {}, images, handleError: false);

    if (response.statusCode == 400 && response.statusText == 'connection_to_api_server_failed'.tr) {
      showCustomSnackBar('max_file_size_2mb'.tr);
      return response;
    }
    return response;
  }

  @override
  Future<Response> deleteSavedPrescriptionImages() async {
    return await apiClient.deleteData(AppConstants.deleteSavedFilesUri, handleError: false);
  }
}

// SUMMARY
// Server calls for the pharmacy checkout: posts a prescription request with its images, and lists,
// uploads to and clears the customer's saved prescription library.
