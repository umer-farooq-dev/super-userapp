import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/features/classifieds/screens/classified_create_screen.dart';
import 'package:sixam_mart/features/reels/screens/user_go_live_screen.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/features/voice_pack/widgets/voice_speaker_button.dart';

class SuperAppCreateSheet extends StatelessWidget {
  const SuperAppCreateSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const SuperAppCreateSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final features = Get.isRegistered<SplashController>()
        ? Get.find<SplashController>().configModel?.superAppFeatures
        : null;
    final bool liveEnabled = features?.liveSelling ?? true;
    final bool classifiedsEnabled = features?.c2cClassifieds ?? true;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      decoration: const BoxDecoration(
        color: Color(0xFF0F1915),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 16),
            const Row(
              children: [
                Icon(Icons.add_circle_rounded, color: Color(0xFF2EEB94), size: 26),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Que voulez-vous faire ?',
                    style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800),
                  ),
                ),
                VoiceSpeakerButton(promptKey: 'classifieds_intro', color: Colors.white, size: 24),
              ],
            ),
            const SizedBox(height: 18),
            if (classifiedsEnabled)
              _CreateOptionTile(
                icon: Icons.add_a_photo_rounded,
                badge: 'PHOTO • VIDÉO • VOIX',
                title: 'Publier un Article',
                subtitle: 'Filmez ou photographiez et parlez au micro pour vendre',
                gradient: const [Color(0xFF039D55), Color(0xFF059669)],
                onTap: () {
                  Navigator.pop(context);
                  Get.to(() => const ClassifiedCreateScreen());
                },
              ),
            if (classifiedsEnabled && liveEnabled) const SizedBox(height: 12),
            if (liveEnabled)
              _CreateOptionTile(
                icon: Icons.sensors_rounded,
                badge: 'EN DIRECT',
                title: 'Lancer une Vente Live',
                subtitle: 'Montrez vos produits en direct et recevez des commandes',
                gradient: const [Color(0xFF14532D), Color(0xFFE11D48)],
                onTap: () {
                  Navigator.pop(context);
                  Get.to(() => const UserGoLiveScreen());
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _CreateOptionTile extends StatelessWidget {
  final IconData icon;
  final String badge;
  final String title;
  final String subtitle;
  final List<Color> gradient;
  final VoidCallback onTap;

  const _CreateOptionTile({
    required this.icon,
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: gradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: Colors.white, size: 30),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.black26,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        badge,
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      title,
                      style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 12),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}
