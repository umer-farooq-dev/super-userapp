import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/features/classifieds/screens/classified_create_screen.dart';
import 'package:sixam_mart/features/classifieds/screens/classified_screen.dart';
import 'package:sixam_mart/features/monetization/screens/boost_and_kyc_screen.dart';
import 'package:sixam_mart/features/reels/screens/tiktok_reels_screen.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/features/voice_pack/widgets/voice_speaker_button.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

/// Visual, low-literacy friendly SuperApp hub rendered at the top of module
/// home screens, giving 1-tap access to TikTok Reels/LIVE, Classifieds,
/// 1-tap Camera+Mic selling, and Post Boost/KYC, gated by Admin feature flags.
class SuperAppVisualHubWidget extends StatelessWidget {
  const SuperAppVisualHubWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final features = Get.isRegistered<SplashController>()
        ? Get.find<SplashController>().configModel?.superAppFeatures
        : null;
    final bool liveEnabled = features?.liveSelling ?? true;
    final bool classifiedsEnabled = features?.c2cClassifieds ?? true;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Dimensions.paddingSizeDefault,
        Dimensions.paddingSizeSmall,
        Dimensions.paddingSizeDefault,
        Dimensions.paddingSizeSmall,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFE11D48),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.play_arrow_rounded, color: Colors.white, size: 14),
                    SizedBox(width: 2),
                    Text(
                      'SUPERAPP',
                      style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 0.6),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'live_reels'.tr,
                  style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const VoiceSpeakerButton(promptKey: 'home_welcome', size: 22),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 108,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                if (liveEnabled)
                  _HubCard(
                    title: 'LIVE & Reels',
                    subtitle: 'Vidéo 9:16',
                    icon: Icons.live_tv_rounded,
                    badge: 'LIVE',
                    colors: const [Color(0xFF18181B), Color(0xFFE11D48)],
                    onTap: () => Get.to(() => const TikTokReelsScreen()),
                  ),
                if (classifiedsEnabled) ...[
                  const SizedBox(width: 10),
                  _HubCard(
                    title: 'classifieds'.tr,
                    subtitle: 'Auto • Tel • Immo',
                    icon: Icons.storefront_rounded,
                    colors: const [Color(0xFF065F46), Color(0xFF10B981)],
                    onTap: () => Get.to(() => const ClassifiedsScreen()),
                  ),
                  const SizedBox(width: 10),
                  _HubCard(
                    title: 'Vendre',
                    subtitle: 'Photo + Micro',
                    icon: Icons.add_a_photo_rounded,
                    badge: 'MIC',
                    colors: const [Color(0xFFC2410C), Color(0xFFF59E0B)],
                    onTap: () => Get.to(() => const ClassifiedCreateScreen()),
                  ),
                ],
                const SizedBox(width: 10),
                _HubCard(
                  title: 'boost_kyc'.tr,
                  subtitle: 'Pub & CNIB',
                  icon: Icons.rocket_launch_rounded,
                  colors: const [Color(0xFF312E81), Color(0xFF6366F1)],
                  onTap: () => Get.to(() => const BoostAndKycScreen()),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HubCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final String? badge;
  final List<Color> colors;
  final VoidCallback onTap;

  const _HubCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.colors,
    required this.onTap,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: 136,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: colors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, color: Colors.white, size: 22),
                  ),
                  if (badge != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        badge!,
                        style: TextStyle(
                          color: colors.last,
                          fontSize: 9,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w800),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 10),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
