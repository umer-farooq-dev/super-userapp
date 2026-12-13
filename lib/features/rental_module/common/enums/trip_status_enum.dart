import 'package:flutter/material.dart';

enum TripStatusEnum{
  pending,
  confirmed,
  ongoing,
  completed,
  canceled,
  paymentFailed,
}

extension TripStatusEnumApiValue on TripStatusEnum {
  /// The value the API actually sends in `trip_status`.
  ///
  /// Dart's `.name` returns the identifier as written — `paymentFailed` — but the
  /// backend sends snake_case, `payment_failed`. Every
  /// `tripStatus == TripStatusEnum.paymentFailed.name` comparison was therefore
  /// silently false: the trip-details header rendered an empty `SizedBox` beside
  /// a meaningless tick, and `Pay Now` never appeared for a trip that had
  /// actually failed payment.
  ///
  /// The other values are single words, so `.name` already matches the wire
  /// format for them and they fall through unchanged.
  String get apiValue => this == TripStatusEnum.paymentFailed ? 'payment_failed' : name;
}

extension TripStatusEnumColor on TripStatusEnum {
  static Color of(String? status) {
    switch(status) {
      case 'completed': return const Color(0xFF303030);
      case 'canceled': return Colors.red;
      case 'ongoing': return const Color(0xFFBF6A02);
      case 'on_the_way': return Colors.orange;
      case 'confirmed': return Colors.teal;
      case 'pending': return Colors.blue;
      case 'payment_failed': return Colors.redAccent;
      default: return Colors.grey;
    }
  }

  // Only a status whose design fixes its own fill; the rest are tinted from their colour.
  static Color? backgroundOf(String? status) {
    switch(status) {
      case 'ongoing': return const Color(0xFFFFF1C2);
      case 'completed': return const Color(0xFFEDEDED);
      default: return null;
    }
  }
}

// SUMMARY
// The statuses a rental trip moves through, the value each one takes on the wire, and the colour it
// is shown in.
