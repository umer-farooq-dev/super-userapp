import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/features/auth/screens/sign_in_screen.dart';
import 'package:sixam_mart/features/language/controllers/language_controller.dart';
import 'package:sixam_mart/features/onboard/helpers/default_zone_helper.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/helper/route_helper.dart';
import 'package:video_player/video_player.dart';

class OnBoardingNewScreen extends StatefulWidget {
  final bool fromProfileReplay;
  const OnBoardingNewScreen({super.key, this.fromProfileReplay = false});

  @override
  State<OnBoardingNewScreen> createState() => _OnBoardingNewScreenState();
}

class _OnBoardingNewScreenState extends State<OnBoardingNewScreen> {
  static const Color _superGreen = Color(0xFF039D55);
  static const Color _accentGreen = Color(0xFF2EEB94);

  VideoPlayerController? _videoController;
  AudioPlayer? _voicePlayer;
  bool _videoReady = false;
  bool _isMuted = false;
  bool _isRouting = false;
  String _selectedLang = 'fr';

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<LocalizationController>()) {
      _selectedLang = Get.find<LocalizationController>().locale.languageCode == 'en' ? 'en' : 'fr';
    }
    _initIntroMedia();
  }

  Map<String, String> get _adminAudioUrls {
    if (!Get.isRegistered<SplashController>()) return const <String, String>{};
    return Get.find<SplashController>().configModel?.superAppFeatures?.introAudioUrls ?? const <String, String>{};
  }

  String? get _adminVideoUrl {
    if (!Get.isRegistered<SplashController>()) return null;
    final String? url = Get.find<SplashController>().configModel?.superAppFeatures?.introVideoUrl;
    return (url != null && url.startsWith('http')) ? url : null;
  }

  Future<void> _initIntroMedia() async {
    final String? remoteUrl = _adminVideoUrl;
    VideoPlayerController ctrl = remoteUrl != null
        ? VideoPlayerController.networkUrl(Uri.parse(remoteUrl))
        : VideoPlayerController.asset('assets/video/intro_superapp.mp4');
    _videoController = ctrl;
    try {
      await ctrl.initialize();
    } catch (_) {
      if (remoteUrl != null) {
        await ctrl.dispose();
        ctrl = VideoPlayerController.asset('assets/video/intro_superapp.mp4');
        _videoController = ctrl;
        try {
          await ctrl.initialize();
        } catch (_) {
          if (mounted) setState(() => _videoReady = false);
          return;
        }
      } else {
        if (mounted) setState(() => _videoReady = false);
        return;
      }
    }

    final bool hasCustomAudioForLang = _adminAudioUrls.containsKey(_selectedLang);
    await ctrl.setLooping(true);
    await ctrl.setVolume((_selectedLang == 'fr' && !hasCustomAudioForLang && !_isMuted) ? 1.0 : 0.0);
    await ctrl.play();
    if (mounted) {
      setState(() => _videoReady = true);
    }
    if (hasCustomAudioForLang || _selectedLang != 'fr') {
      await _playVoiceForLang(_selectedLang);
    }
  }

  Future<void> _playVoiceForLang(String lang) async {
    _voicePlayer ??= AudioPlayer();
    await _voicePlayer!.stop();
    if (_isMuted) return;

    final String? customAudioUrl = _adminAudioUrls[lang];
    if (customAudioUrl != null && customAudioUrl.startsWith('http')) {
      await _videoController?.setVolume(0.0);
      await _voicePlayer!.play(UrlSource(customAudioUrl));
      return;
    }

    if (lang == 'en') {
      await _videoController?.setVolume(0.0);
      await _voicePlayer!.play(AssetSource('audio/intro_voice_en.mp3'));
    } else {
      await _videoController?.setVolume(1.0);
      await _videoController?.seekTo(Duration.zero);
      await _videoController?.play();
    }
  }

  Future<void> _switchLanguage(String lang) async {
    setState(() => _selectedLang = lang);
    if ((lang == 'fr' || lang == 'en') && Get.isRegistered<LocalizationController>()) {
      Get.find<LocalizationController>().setLanguage(
        Locale(lang, lang == 'fr' ? 'BF' : 'US'),
      );
    }
    await _playVoiceForLang(lang);
  }

  Future<void> _toggleMute() async {
    setState(() => _isMuted = !_isMuted);
    if (_isMuted) {
      await _videoController?.setVolume(0.0);
      await _voicePlayer?.stop();
    } else {
      await _playVoiceForLang(_selectedLang);
    }
  }

  Future<void> _goDirectlyToFeed() async {
    if (_isRouting) return;
    if (widget.fromProfileReplay) {
      Get.back();
      return;
    }
    setState(() => _isRouting = true);
    try {
      await _voicePlayer?.stop();
      await _videoController?.pause();
      if (Get.isRegistered<SplashController>()) {
        Get.find<SplashController>().disableIntro();
      }
      await DefaultZoneHelper.ensureReadyForFeed();
      Get.offAllNamed(RouteHelper.getInitialRoute(fromSplash: true));
    } finally {
      if (mounted) setState(() => _isRouting = false);
    }
  }

  Future<void> _goToCreateAccount() async {
    if (_isRouting) return;
    setState(() => _isRouting = true);
    try {
      await _voicePlayer?.stop();
      await _videoController?.pause();
      if (Get.isRegistered<SplashController>()) {
        Get.find<SplashController>().disableIntro();
      }
      await DefaultZoneHelper.ensureReadyForFeed();
      Get.offAllNamed(RouteHelper.getInitialRoute(fromSplash: true));
      Future.delayed(const Duration(milliseconds: 250), () {
        Get.to(() => const SignInScreen(exitFromApp: false, backFromThis: true));
      });
    } finally {
      if (mounted) setState(() => _isRouting = false);
    }
  }

  @override
  void dispose() {
    _voicePlayer?.dispose();
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isEn = _selectedLang == 'en';
    return Scaffold(
      backgroundColor: const Color(0xFF061B12),
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (_videoReady && _videoController != null)
            FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: _videoController!.value.size.width,
                height: _videoController!.value.size.height,
                child: VideoPlayer(_videoController!),
              ),
            )
          else
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF072B1C), Color(0xFF04140D)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: const Center(
                child: CircularProgressIndicator(color: _accentGreen),
              ),
            ),

          // Subtle top & bottom gradient scrims so controls are effortlessly legible
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withValues(alpha: 0.45),
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.82),
                  ],
                  stops: const [0.0, 0.48, 1.0],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      if (widget.fromProfileReplay)
                        IconButton(
                          onPressed: () => Get.back(),
                          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
                        ),
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _LangAudioChip(
                                label: '🔊 Français',
                                selected: _selectedLang == 'fr',
                                onTap: () => _switchLanguage('fr'),
                              ),
                              if (_adminAudioUrls.containsKey('moore')) ...[
                                const SizedBox(width: 8),
                                _LangAudioChip(
                                  label: '🔊 Mooré',
                                  selected: _selectedLang == 'moore',
                                  onTap: () => _switchLanguage('moore'),
                                ),
                              ],
                              if (_adminAudioUrls.containsKey('dioula')) ...[
                                const SizedBox(width: 8),
                                _LangAudioChip(
                                  label: '🔊 Dioula',
                                  selected: _selectedLang == 'dioula',
                                  onTap: () => _switchLanguage('dioula'),
                                ),
                              ],
                              const SizedBox(width: 8),
                              _LangAudioChip(
                                label: '🔊 English',
                                selected: _selectedLang == 'en',
                                onTap: () => _switchLanguage('en'),
                              ),
                            ],
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: _toggleMute,
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.black45,
                        ),
                        icon: Icon(
                          _isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                          color: _accentGreen,
                        ),
                      ),
                    ],
                  ),

                  Container(
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0A1E15).withValues(alpha: 0.88),
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(color: _accentGreen.withValues(alpha: 0.35), width: 1.4),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.graphic_eq_rounded, color: _accentGreen, size: 20),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                isEn
                                    ? 'Swipe Videos • Live Shopping • Voice Selling'
                                    : 'Vidéos • Ventes Live • Achat & Vente Vocale',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: ElevatedButton.icon(
                            onPressed: _isRouting ? null : _goDirectlyToFeed,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _superGreen,
                              foregroundColor: Colors.white,
                              elevation: 4,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                            icon: _isRouting
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                                  )
                                : const Icon(Icons.play_circle_fill_rounded, size: 26),
                            label: Text(
                              widget.fromProfileReplay
                                  ? (isEn ? 'Back to SuperApp' : 'Retour aux Vidéos')
                                  : (isEn ? 'Watch Posts & Live Now' : 'Voir les Vidéos & Directs'),
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                            ),
                          ),
                        ),
                        if (!widget.fromProfileReplay) ...[
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: OutlinedButton.icon(
                              onPressed: _isRouting ? null : _goToCreateAccount,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: BorderSide(color: _accentGreen.withValues(alpha: 0.7), width: 1.4),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              ),
                              icon: const Icon(Icons.person_add_alt_1_rounded, color: _accentGreen, size: 20),
                              label: Text(
                                isEn ? 'Create Account / Sign In' : 'Créer un Compte / Connexion',
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LangAudioChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _LangAudioChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF039D55) : Colors.black54,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? const Color(0xFF2EEB94) : Colors.white24,
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
