import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/features/chat/controllers/voice_chat_controller.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';

class QuickOfferBarWidget extends StatelessWidget {
  final int conversationId;
  final double basePrice;
  final int? classifiedListingId;
  final VoidCallback? onVoiceRecordTap;

  const QuickOfferBarWidget({
    super.key,
    required this.conversationId,
    required this.basePrice,
    this.classifiedListingId,
    this.onVoiceRecordTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool quickOfferEnabled = Get.isRegistered<SplashController>()
        ? (Get.find<SplashController>().configModel?.superAppFeatures?.quickOfferEnabled ?? true)
        : true;

    return GetBuilder<VoiceChatController>(
      builder: (ctrl) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            border: Border(top: BorderSide(color: Colors.grey.shade200)),
          ),
          child: Row(
            children: [
              if (quickOfferEnabled) ...[
                ActionChip(
                  label: const Text('-10%'),
                  onPressed: ctrl.isSending
                      ? null
                      : () => ctrl.sendQuickOffer(
                            conversationId: conversationId,
                            offerAmount: ctrl.computeDiscountedOffer(basePrice, -10),
                            offerPercent: -10,
                            classifiedListingId: classifiedListingId,
                          ),
                ),
                const SizedBox(width: 8),
                ActionChip(
                  label: const Text('-20%'),
                  onPressed: ctrl.isSending
                      ? null
                      : () => ctrl.sendQuickOffer(
                            conversationId: conversationId,
                            offerAmount: ctrl.computeDiscountedOffer(basePrice, -20),
                            offerPercent: -20,
                            classifiedListingId: classifiedListingId,
                          ),
                ),
              ],
              const Spacer(),
              IconButton.filled(
                style: IconButton.styleFrom(backgroundColor: const Color(0xFF10B981)),
                onPressed: onVoiceRecordTap,
                icon: const Icon(Icons.mic_rounded, color: Colors.white),
                tooltip: 'Voice Note',
              ),
            ],
          ),
        );
      },
    );
  }
}
