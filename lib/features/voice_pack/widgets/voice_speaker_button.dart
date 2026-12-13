import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/features/voice_pack/controllers/voice_pack_controller.dart';

class VoiceSpeakerButton extends StatelessWidget {
  final String promptKey;
  final double size;
  final Color? color;

  const VoiceSpeakerButton({
    super.key,
    required this.promptKey,
    this.size = 20,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final bool voiceEnabled = Get.isRegistered<SplashController>()
        ? (Get.find<SplashController>().configModel?.superAppFeatures?.voiceFirstUx ?? true)
        : true;
    if (!voiceEnabled || !Get.isRegistered<VoicePackController>()) {
      return const SizedBox.shrink();
    }

    return GetBuilder<VoicePackController>(
      builder: (controller) {
        final bool isPlaying = controller.playingKey == promptKey;
        return InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => controller.playPrompt(promptKey),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Icon(
              isPlaying ? Icons.volume_up_rounded : Icons.volume_up_outlined,
              size: size,
              color: isPlaying ? Theme.of(context).primaryColor : (color ?? Theme.of(context).hintColor),
            ),
          ),
        );
      },
    );
  }
}
