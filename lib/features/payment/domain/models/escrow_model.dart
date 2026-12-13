class BfGatewayModel {
  final String key;
  final String title;
  final String mode;

  const BfGatewayModel({
    required this.key,
    required this.title,
    this.mode = 'test',
  });

  factory BfGatewayModel.fromJson(Map<String, dynamic> json) {
    return BfGatewayModel(
      key: json['key']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      mode: json['mode']?.toString() ?? 'test',
    );
  }
}

class IntercityHubModel {
  final int id;
  final String cityName;
  final String hubName;
  final String carrierName;
  final double baseFeeXof;

  const IntercityHubModel({
    required this.id,
    required this.cityName,
    required this.hubName,
    required this.carrierName,
    this.baseFeeXof = 0,
  });

  factory IntercityHubModel.fromJson(Map<String, dynamic> json) {
    return IntercityHubModel(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      cityName: json['city_name']?.toString() ?? '',
      hubName: json['hub_name']?.toString() ?? '',
      carrierName: json['carrier_name']?.toString() ?? '',
      baseFeeXof: double.tryParse(json['base_fee_xof']?.toString() ?? '') ?? 0,
    );
  }
}

class EscrowTransactionModel {
  final int id;
  final String gateway;
  final double amount;
  final double commissionAmount;
  final double netSellerAmount;
  final String deliveryOtp;
  final String status;
  final String? disputeReason;

  const EscrowTransactionModel({
    required this.id,
    required this.gateway,
    required this.amount,
    required this.commissionAmount,
    required this.netSellerAmount,
    required this.deliveryOtp,
    required this.status,
    this.disputeReason,
  });

  factory EscrowTransactionModel.fromJson(Map<String, dynamic> json) {
    return EscrowTransactionModel(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      gateway: json['gateway']?.toString() ?? '',
      amount: double.tryParse(json['amount']?.toString() ?? '') ?? 0,
      commissionAmount: double.tryParse(json['commission_amount']?.toString() ?? '') ?? 0,
      netSellerAmount: double.tryParse(json['net_seller_amount']?.toString() ?? '') ?? 0,
      deliveryOtp: json['delivery_otp']?.toString() ?? '',
      status: json['status']?.toString() ?? 'held',
      disputeReason: json['dispute_reason']?.toString(),
    );
  }
}
