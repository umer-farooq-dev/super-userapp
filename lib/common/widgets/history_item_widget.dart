import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/models/transaction_model.dart';
import 'package:sixam_mart/helper/date_converter.dart';
import 'package:sixam_mart/helper/price_converter.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/images.dart';
import 'package:sixam_mart/util/styles.dart';

class HistoryItemWidget extends StatelessWidget {
  final int index;
  final bool fromWallet;
  final List<Transaction>? data;
  const HistoryItemWidget({super.key, required this.index, required this.fromWallet, required this.data});

  static const Set<String> _walletDebitTypes = {
    'order_place', 'partial_payment', 'ride_booking', 'service_booking', 'trip_booking', 'pro_subscription',
  };

  static bool isWalletDebit(String? transactionType) => _walletDebitTypes.contains(transactionType);

  String _description(Transaction transaction) {
    switch(transaction.transactionType) {
      case 'add_fund':
        final double bonus = transaction.adminBonus ?? 0;
        return '${'added_via'.tr} ${(transaction.reference ?? '').replaceAll('_', ' ')} ${bonus != 0 ? '(${'bonus'.tr} = $bonus)' : ''}';
      case 'partial_payment':
        return _withOrderId('spend_on_order'.tr, transaction.reference);
      case 'loyalty_point':
        return 'converted_from_loyalty_point'.tr;
      case 'referrer':
        return 'earned_by_referral'.tr;
      case 'order_place':
      case 'trip_booking':
      case 'rental_deposit_refund':
      case 'CashBack':
        return _withOrderId(transaction.transactionType!.tr, transaction.reference);
      default:
        return (transaction.transactionType ?? '').tr;
    }
  }

  // The reference on order driven entries is the order or trip id.
  String _withOrderId(String label, String? reference) {
    if(reference == null || reference.isEmpty) {
      return label;
    }
    return '$label # $reference';
  }

  @override
  Widget build(BuildContext context) {
    final bool walletDebit = isWalletDebit(data![index].transactionType);

    return Column(children: [
      Row(
        children: [
          Flexible(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              fromWallet ? Row(children: [
            
                walletDebit
                    ? Image.asset(Images.walletDebitIcon, height: 15, width: 15)
                    : Image.asset(Images.walletCreditIcon, height: 15, width: 15),
                const SizedBox(width: Dimensions.paddingSizeExtraSmall),
            
                Text(walletDebit
                    // `admin_bonus` is only sent on wallet rows and `credit`/`debit` can be
                    // absent too, so default rather than force-unwrap — a null here threw
                    // while building the row and took the whole history down.
                    ? '- ${PriceConverter.convertPrice((data![index].debit ?? 0) + (data![index].adminBonus ?? 0))}'
                    : '+ ${PriceConverter.convertPrice((data![index].credit ?? 0) + (data![index].adminBonus ?? 0))}',
                  style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault), maxLines: 1, overflow: TextOverflow.ellipsis, textDirection: TextDirection.ltr,
                ),
              ]) : Row(children: [
            
                data![index].transactionType == 'point_to_wallet'? Image.asset(Images.debitIcon, height: 13, width: 13) : Image.asset(Images.creditIcon, height: 13, width: 13),
                const SizedBox(width: Dimensions.paddingSizeExtraSmall),
            
                Text(data![index].transactionType == 'point_to_wallet'? '-${(data![index].debit ?? 0).toStringAsFixed(0)}'
                    : '+${(data![index].credit ?? 0).toStringAsFixed(0)}',
                    style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault), maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(width: Dimensions.paddingSizeExtraSmall),
            
                Text('points'.tr, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall,color: Theme.of(context).disabledColor),
                )]),
              const SizedBox(height: Dimensions.paddingSizeExtraSmall),
            
              Text(
                _description(data![index]),
                style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeExtraSmall,color: Theme.of(context).hintColor),
                maxLines: 2, overflow: TextOverflow.ellipsis,
              ),
            ]),
          ),
          const SizedBox(width: Dimensions.paddingSizeDefault),

          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(
              // `created_at` can be missing or unparseable; render nothing rather than throw.
              data![index].createdAt != null ? DateConverter.dateToDateAndTimeAm(data![index].createdAt!) : '',
              style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall,color: Theme.of(context).hintColor),
              maxLines: 1, overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: Dimensions.paddingSizeExtraSmall),

            Text(
              fromWallet ? walletDebit ? 'debit'.tr : 'credit'.tr : data![index].transactionType == 'point_to_wallet'  ? 'debit'.tr : 'credit'.tr,
              style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: fromWallet ? walletDebit
                  ? Colors.red : Colors.green : data![index].transactionType == 'point_to_wallet' ? Colors.red : Colors.green),
              maxLines: 1, overflow: TextOverflow.ellipsis,
            ),
          ]),

        ]),

      index == data!.length-1 ? const SizedBox() : Padding(
        padding: const EdgeInsets.only(top: Dimensions.paddingSizeDefault),
        child: Divider(color: Theme.of(context).disabledColor),
      ),

    ]);
  }
}

// SUMMARY
// One row of a wallet or loyalty point history: whether the entry took money out or put it in, the amount with its
// sign, what it was for (with the order or trip it belongs to), and when it happened.
