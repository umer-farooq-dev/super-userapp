import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';

class VoiceAddressWidget extends StatelessWidget {
  final String? existingVoiceUrl;
  final int? existingDurationSec;
  final VoidCallback onRecordTap;
  final VoidCallback? onPlayTap;

  const VoiceAddressWidget({
    super.key,
    this.existingVoiceUrl,
    this.existingDurationSec,
    required this.onRecordTap,
    this.onPlayTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool voiceEnabled = Get.isRegistered<SplashController>()
        ? (Get.find<SplashController>().configModel?.superAppFeatures?.voiceFirstUx ?? true)
        : true;
    final int maxSec = Get.isRegistered<SplashController>()
        ? (Get.find<SplashController>().configModel?.superAppFeatures?.voiceAddressMaxSec ?? 15)
        : 15;

    if (!voiceEnabled) return const SizedBox.shrink();

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            const CircleAvatar(
              backgroundColor: Color(0xFFD1FAE5),
              child: Icon(Icons.mic_rounded, color: Color(0xFF065F46)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('voice_address'.tr, style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text(
                    existingVoiceUrl != null
                        ? 'Attached (${existingDurationSec ?? 0}s)'
                        : 'Max ${maxSec}s direction for rider',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            if (existingVoiceUrl != null && onPlayTap != null)
              IconButton(
                icon: const Icon(Icons.play_arrow_rounded),
                onPressed: onPlayTap,
              ),
            TextButton(
              onPressed: onRecordTap,
              child: Text(existingVoiceUrl != null ? 'Replace' : 'Record'),
            ),
          ],
        ),
      ),
    );
  }
}
