import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:sixam_mart/common/models/transaction_model.dart';
import 'package:sixam_mart/common/widgets/history_item_widget.dart';

// The wallet history as the API returned it for a customer who booked a rental trip.
const String _history = '''
{"data":[
 {"credit":10.0,"debit":0.0,"admin_bonus":0.0,"transaction_type":"CashBack","reference":"100529","created_at":"2026-11-04 18:11:59"},
 {"credit":0.0,"debit":85.0,"admin_bonus":0.0,"transaction_type":"trip_booking","reference":"100485","created_at":"2026-11-04 14:55:20"},
 {"credit":0.0,"debit":10.0,"admin_bonus":0.0,"transaction_type":"pro_subscription","reference":"pro_subscription_10135","created_at":"2026-11-03 10:36:59"},
 {"credit":120.05,"debit":0.0,"admin_bonus":0.0,"transaction_type":"order_refund","reference":"102971","created_at":"2026-11-02 11:13:31"},
 {"credit":0.0,"debit":2045.0,"admin_bonus":0.0,"transaction_type":"order_place","reference":"103027","created_at":"2026-10-29 17:33:38"}
],"pagination":{"current_page":1,"last_page":25,"per_page":10,"total":245,"from":1,"to":5}}''';

void main() {
  final List<Transaction> rows = TransactionModel.fromJson(jsonDecode(_history) as Map<String, dynamic>).data!;

  test('every row where money left the wallet is shown as a debit, and every other as a credit', () {
    for(final Transaction row in rows) {
      expect(HistoryItemWidget.isWalletDebit(row.transactionType), (row.debit ?? 0) > 0, reason: '${row.transactionType} #${row.reference}');
    }
  });

  test('a trip booking takes money out', () {
    expect(HistoryItemWidget.isWalletDebit('trip_booking'), isTrue);
  });

  test('money coming back in is never a debit', () {
    for(final String? type in <String?>['CashBack', 'order_refund', 'add_fund', 'loyalty_point', 'referrer', null]) {
      expect(HistoryItemWidget.isWalletDebit(type), isFalse, reason: type);
    }
  });

  test('the other bookings that spend the wallet are debits too', () {
    for(final String type in ['order_place', 'partial_payment', 'ride_booking', 'service_booking', 'pro_subscription']) {
      expect(HistoryItemWidget.isWalletDebit(type), isTrue, reason: type);
    }
  });
}

// SUMMARY
// Checks the wallet history tells a debit from a credit: the rows of a real response, trip bookings included,
// are classed by whether money left the wallet.
