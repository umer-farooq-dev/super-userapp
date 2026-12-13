import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/features/chat/controllers/voice_chat_controller.dart';

class VoiceMessageBubbleWidget extends StatelessWidget {
  final String voiceUrl;
  final int? durationSec;
  final bool isMe;

  const VoiceMessageBubbleWidget({
    super.key,
    required this.voiceUrl,
    this.durationSec,
    this.isMe = true,
  });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<VoiceChatController>(
      builder: (ctrl) {
        final bool isPlaying = ctrl.playingUrl == voiceUrl;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: isMe ? const Color(0xFF10B981) : Colors.grey.shade200,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: Icon(
                  isPlaying ? Icons.stop_rounded : Icons.play_arrow_rounded,
                  color: isMe ? Colors.white : Colors.black87,
                ),
                onPressed: () => ctrl.togglePlayVoice(voiceUrl),
              ),
              const SizedBox(width: 8),
              Icon(Icons.graphic_eq_rounded, color: isMe ? Colors.white70 : Colors.black54, size: 22),
              const SizedBox(width: 8),
              Text(
                '${durationSec ?? 0}s',
                style: TextStyle(color: isMe ? Colors.white : Colors.black87, fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        );
      },
    );
  }
}
