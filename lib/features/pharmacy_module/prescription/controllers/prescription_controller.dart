import 'package:get/get.dart';
import 'package:sixam_mart/api/api_client.dart';
import 'package:sixam_mart/api/response_parser.dart';
import 'package:sixam_mart/common/widgets/custom_snackbar.dart';
import 'package:sixam_mart/features/pharmacy_module/prescription/domain/models/prescription_request_model.dart';
import 'package:sixam_mart/features/pharmacy_module/prescription/domain/services/prescription_service_interface.dart';

class PrescriptionController extends GetxController implements GetxService {
  final PrescriptionServiceInterface prescriptionServiceInterface;
  PrescriptionController({required this.prescriptionServiceInterface});

  PrescriptionRequestListModel? _requestList;
  PrescriptionRequestListModel? get requestList => _requestList;

  Future<void> getPrescriptionRequests(int offset) async {
    // The list already held stays on screen while page 1 reloads, so only the very first load shows a loader.
    final PrescriptionRequestListModel? page = await prescriptionServiceInterface.getPrescriptionRequests(offset);
    if(page == null) {
      // A failed first page still ends the loader, as an empty list.
      _requestList ??= const PrescriptionRequestListModel(requests: [], totalSize: 0, offset: 1);
    } else if(offset == 1 || _requestList == null) {
      _requestList = page;
    } else {
      _requestList = PrescriptionRequestListModel(
        requests: [..._requestList!.requests, ...page.requests], totalSize: page.totalSize, offset: page.offset,
      );
    }
    update();
  }

  void clearPrescriptionRequests() {
    _requestList = null;
    update();
  }

  PharmacyResponseModel? _offerDetails;
  PharmacyResponseModel? get offerDetails => _offerDetails;

  bool _isOfferDetailsLoading = false;
  bool get isOfferDetailsLoading => _isOfferDetailsLoading;

  Set<int> _acceptedAlternativeIds = {};

  bool isAlternativeAccepted(int? alternativeId) => _acceptedAlternativeIds.contains(alternativeId);

  List<PrescriptionItemModel> get orderedItems => [
    ...?_offerDetails?.availableItems,
    for(final PrescriptionItemModel item in _offerDetails?.unavailableItems ?? const [])
      ...item.alternatives.where((PrescriptionItemModel alternative) => _acceptedAlternativeIds.contains(alternative.id)),
  ];

  Future<void> getOfferDetails(int requestId, int offerId) async {
    _offerDetails = null;
    _isOfferDetailsLoading = true;
    update();
    _offerDetails = await prescriptionServiceInterface.getOfferDetails(requestId, offerId);
    // Alternatives start accepted, matching the design; the customer unticks the ones they don't want.
    _acceptedAlternativeIds = {
      for(final PrescriptionItemModel item in _offerDetails?.unavailableItems ?? const [])
        for(final PrescriptionItemModel alternative in item.alternatives) ?alternative.id,
    };
    _isOfferDetailsLoading = false;
    update();
  }

  Future<void> cancelPrescriptionRequest(int requestId) async {
    final Response response = await prescriptionServiceInterface.cancelPrescriptionRequest(requestId);
    if(ApiClient.isSuccessCode(response.statusCode)) {
      showCustomSnackBar(ResponseParser.successMessageOf(response) ?? 'request_cancelled_successfully'.tr, isError: false);
      // The list shows each request's state, so it is reloaded to drop or mark the cancelled one.
      getPrescriptionRequests(1);
    }
  }

  void toggleAlternative(int? alternativeId) {
    if(alternativeId == null) {
      return;
    }
    if(!_acceptedAlternativeIds.remove(alternativeId)) {
      _acceptedAlternativeIds.add(alternativeId);
    }
    update();
  }
}

// SUMMARY
// Holds the customer's prescription requests for the list screen and the pharmacy home count: refreshes the
// first page in the background while the held list stays shown, appends later pages as the list scrolls, and
// keeps the held list, or ends on an empty one, when loading fails, and drops it on logout. Also holds the offer opened
// in request details, which of its alternatives the customer keeps, and the items that go to checkout, and
// cancels a request, then reloads the list.
