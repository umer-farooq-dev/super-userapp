import 'package:get/get_connect/http/src/response/response.dart';
import 'package:sixam_mart/api/api_client.dart';
import 'package:sixam_mart/api/response_parser.dart';
import 'package:sixam_mart/features/pharmacy_module/prescription/domain/models/prescription_request_model.dart';
import 'package:sixam_mart/features/pharmacy_module/prescription/domain/repositories/prescription_repository_interface.dart';
import 'package:sixam_mart/features/pharmacy_module/prescription/domain/services/prescription_service_interface.dart';

class PrescriptionService implements PrescriptionServiceInterface {
  final PrescriptionRepositoryInterface prescriptionRepositoryInterface;
  PrescriptionService({required this.prescriptionRepositoryInterface});

  @override
  Future<PrescriptionRequestListModel?> getPrescriptionRequests(int offset) async {
    final Response response = await prescriptionRepositoryInterface.getPrescriptionRequests(offset);
    if(!ApiClient.isSuccessCode(response.statusCode) || response.body is! Map) {
      return null;
    }
    return PrescriptionRequestListModel.fromJson(Map<String, dynamic>.from(response.body));
  }

  @override
  Future<PharmacyResponseModel?> getOfferDetails(int requestId, int offerId) async {
    final Response response = await prescriptionRepositoryInterface.getOfferDetails(requestId, offerId);
    final Map<String, dynamic>? offer = ApiClient.isSuccessCode(response.statusCode) ? ResponseParser.objectOf(response.body) : null;
    return offer != null ? PharmacyResponseModel.fromJson(offer) : null;
  }

  @override
  Future<Response> cancelPrescriptionRequest(int requestId) async {
    return await prescriptionRepositoryInterface.cancelPrescriptionRequest(requestId);
  }

  @override
  Future<Response> test(int requestId) async {
    return await prescriptionRepositoryInterface.test(requestId);
  }
}

// SUMMARY
// Logic for the prescription feature: turns one page of the customer's prescription requests, and one
// pharmacy's offer with its items, into models, or null when the call fails, and cancels a request.
