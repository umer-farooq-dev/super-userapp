import 'package:get/get.dart';
import 'package:sixam_mart/api/api_client.dart';
import 'package:sixam_mart/features/payment/domain/models/escrow_model.dart';
import 'package:sixam_mart/util/app_constants.dart';

class EscrowController extends GetxController implements GetxService {
  final ApiClient apiClient;
  EscrowController({required this.apiClient});

  List<BfGatewayModel> _gateways = [];
  List<IntercityHubModel> _hubs = [];
  EscrowTransactionModel? _activeEscrow;
  bool _isLoading = false;

  List<BfGatewayModel> get gateways => _gateways;
  List<IntercityHubModel> get hubs => _hubs;
  EscrowTransactionModel? get activeEscrow => _activeEscrow;
  bool get isLoading => _isLoading;

  Future<void> loadGateways() async {
    final Response response = await apiClient.getData(AppConstants.escrowGatewaysUri);
    if (response.statusCode == 200 && response.body is Map) {
      final dynamic content = response.body['content'] ?? response.body;
      final dynamic list = content is Map ? content['gateways'] : null;
      if (list is List) {
        _gateways = list.whereType<Map<String, dynamic>>().map(BfGatewayModel.fromJson).toList();
      }
    }
    update();
  }

  Future<void> loadIntercityHubs() async {
    final Response response = await apiClient.getData(AppConstants.escrowIntercityHubsUri);
    if (response.statusCode == 200 && response.body is Map) {
      final dynamic content = response.body['content'] ?? response.body;
      final dynamic list = content is Map ? content['hubs'] : null;
      if (list is List) {
        _hubs = list.whereType<Map<String, dynamic>>().map(IntercityHubModel.fromJson).toList();
      }
    }
    update();
  }

  Future<EscrowTransactionModel?> holdInEscrow({
    required int sellerId,
    required String gateway,
    required double amount,
    int? orderId,
    int? classifiedListingId,
  }) async {
    _isLoading = true;
    update();

    final Response response = await apiClient.postData(AppConstants.escrowHoldUri, {
      'seller_id': sellerId,
      'gateway': gateway,
      'amount': amount,
      'order_id': ?orderId,
      'classified_listing_id': ?classifiedListingId,
    });

    if (response.statusCode == 200 && response.body is Map) {
      final dynamic content = response.body['content'] ?? response.body;
      final dynamic raw = content is Map ? content['escrow'] : null;
      if (raw is Map<String, dynamic>) {
        _activeEscrow = EscrowTransactionModel.fromJson(raw);
      }
    }

    _isLoading = false;
    update();
    return _activeEscrow;
  }

  Future<bool> openDispute(int escrowId, String reason) async {
    final Response response = await apiClient.postData(
      '${AppConstants.escrowDisputeUri}$escrowId/dispute',
      {'dispute_reason': reason},
    );
    if (response.statusCode == 200 && response.body is Map) {
      final dynamic content = response.body['content'] ?? response.body;
      final dynamic raw = content is Map ? content['escrow'] : null;
      if (raw is Map<String, dynamic>) {
        _activeEscrow = EscrowTransactionModel.fromJson(raw);
      }
      update();
      return true;
    }
    return false;
  }
}
