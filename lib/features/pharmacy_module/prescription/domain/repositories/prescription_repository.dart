import 'package:get/get_connect/http/src/response/response.dart';
import 'package:sixam_mart/api/api_client.dart';
import 'package:sixam_mart/features/pharmacy_module/prescription/domain/repositories/prescription_repository_interface.dart';
import 'package:sixam_mart/util/app_constants.dart';

class PrescriptionRepository implements PrescriptionRepositoryInterface {
  final ApiClient apiClient;
  PrescriptionRepository({required this.apiClient});

  // Matches the page size PaginatedListView counts pages with.
  static const int _pageSize = 10;

  @override
  Future<Response> getPrescriptionRequests(int offset) async {
    return await apiClient.getData('${AppConstants.prescriptionRequestsUri}?limit=$_pageSize&offset=$offset');
  }

  @override
  Future<Response> getOfferDetails(int requestId, int offerId) async {
    return await apiClient.getData('${AppConstants.prescriptionRequestsUri}/$requestId/offers/$offerId');
  }

  @override
  Future<Response> cancelPrescriptionRequest(int requestId) async {
    return await apiClient.putData('${AppConstants.prescriptionRequestsUri}/$requestId/cancel', {});
  }

  @override
  Future<Response> test(int requestId) async {
    return await apiClient.getData('${AppConstants.prescriptionRequestsUri}/$requestId/test');
  }
}

// SUMMARY
// Server calls for the prescription feature: fetches one page of the customer's prescription requests,
// newest first, each with its offers, one pharmacy's offer on a request with its items, and cancels a request.
