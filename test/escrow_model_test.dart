import 'package:flutter_test/flutter_test.dart';
import 'package:sixam_mart/features/payment/domain/models/escrow_model.dart';

void main() {
  test('Escrow models parse BF gateways, intercity hubs, and OTP transaction', () {
    final gw = BfGatewayModel.fromJson({
      'key': 'orange_money',
      'title': 'Orange Money BF',
      'mode': 'test',
    });
    expect(gw.key, 'orange_money');

    final hub = IntercityHubModel.fromJson({
      'id': 1,
      'city_name': 'Ouagadougou',
      'hub_name': 'Gare STMB Gounghin',
      'carrier_name': 'STMB',
      'base_fee_xof': 1500,
    });
    expect(hub.carrierName, 'STMB');
    expect(hub.baseFeeXof, 1500);

    final tx = EscrowTransactionModel.fromJson({
      'id': 7,
      'gateway': 'orange_money',
      'amount': 10000,
      'commission_amount': 500,
      'net_seller_amount': 9500,
      'delivery_otp': '4821',
      'status': 'held',
    });
    expect(tx.deliveryOtp, '4821');
    expect(tx.netSellerAmount, 9500);
    expect(tx.status, 'held');
  });
}
