import 'package:get/get_connect/http/src/response/response.dart';
import 'package:sixam_mart/features/pharmacy_module/prescription/domain/models/prescription_request_model.dart';

abstract class PrescriptionServiceInterface {
  Future<PrescriptionRequestListModel?> getPrescriptionRequests(int offset);
  Future<PharmacyResponseModel?> getOfferDetails(int requestId, int offerId);
  Future<Response> cancelPrescriptionRequest(int requestId);
  Future<Response> test(int requestId);
}

// SUMMARY
// Contract for the prescription feature's logic: one page of the customer's prescription requests, and one
// pharmacy's offer with its items, as models, and cancelling a request.
