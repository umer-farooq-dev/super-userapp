import 'package:get/get_connect/http/src/response/response.dart';

abstract class PrescriptionRepositoryInterface {
  Future<Response> getPrescriptionRequests(int offset);
  Future<Response> getOfferDetails(int requestId, int offerId);
  Future<Response> cancelPrescriptionRequest(int requestId);
  Future<Response> test(int requestId);
}

// SUMMARY
// Contract for the prescription feature's server calls: one page of the customer's prescription requests,
// one pharmacy's offer on a request in full, and cancelling a request.
