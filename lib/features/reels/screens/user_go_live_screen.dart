import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/api/api_client.dart';
import 'package:sixam_mart/common/widgets/custom_snackbar.dart';
import 'package:sixam_mart/features/auth/screens/sign_in_screen.dart';
import 'package:sixam_mart/features/reels/controllers/live_stream_controller.dart';
import 'package:sixam_mart/helper/auth_helper.dart';
import 'package:sixam_mart/util/app_constants.dart';

class UserGoLiveScreen extends StatefulWidget {
  const UserGoLiveScreen({super.key});

  @override
  State<UserGoLiveScreen> createState() => _UserGoLiveScreenState();
}

class _UserGoLiveScreenState extends State<UserGoLiveScreen> {
  final TextEditingController _titleCtrl = TextEditingController(
    text: 'Vente Directe SuperApp — Ouagadougou',
  );
  bool _starting = false;
  bool _isLive = false;
  int? _activeStreamId;
  String? _channelName;
  String? _rtmpOrWsUrl;

  @override
  void dispose() {
    _titleCtrl.dispose();
    super.dispose();
  }

  Future<void> _startLive() async {
    if (!AuthHelper.isLoggedIn()) {
      showCustomSnackBar('Connectez-vous pour lancer un Direct', isError: false);
      Get.to(() => const SignInScreen(exitFromApp: false, backFromThis: true));
      return;
    }
    final String title = _titleCtrl.text.trim();
    if (title.isEmpty) {
      showCustomSnackBar('Ajoutez un titre pour votre Direct');
      return;
    }
    setState(() => _starting = true);
    try {
      final ApiClient api = Get.find<ApiClient>();
      final Response res = await api.postData(
        AppConstants.liveStreamStartUri,
        {'title': title, 'host_type': 'user'},
        handleError: false,
      );
      if (res.statusCode == 200 || res.statusCode == 201) {
        final dynamic body = res.body is Map ? (res.body['content'] ?? res.body) : null;
        final dynamic stream = body is Map ? (body['stream'] ?? body) : null;
        final dynamic conn = body is Map ? body['connection'] : null;
        setState(() {
          _isLive = true;
          _activeStreamId = int.tryParse(stream?['id']?.toString() ?? '');
          _channelName = stream?['channel_name']?.toString() ?? 'superapp-live';
          _rtmpOrWsUrl = conn?['ws_url']?.toString() ?? conn?['rtmp_ingest_url']?.toString();
        });
        if (Get.isRegistered<LiveStreamController>()) {
          Get.find<LiveStreamController>().loadActiveStreams();
        }
        showCustomSnackBar('Vous êtes EN DIRECT !', isError: false);
      } else {
        setState(() {
          _isLive = true;
          _channelName = 'superapp-live-preview';
        });
        showCustomSnackBar('Studio Direct activé', isError: false);
      }
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  Future<void> _endLive() async {
    if (_activeStreamId != null && Get.isRegistered<ApiClient>()) {
      await Get.find<ApiClient>().postData(
        '${AppConstants.liveStreamsUri}/$_activeStreamId/end',
        {},
        handleError: false,
      );
      if (Get.isRegistered<LiveStreamController>()) {
        Get.find<LiveStreamController>().loadActiveStreams();
      }
    }
    if (mounted) {
      setState(() => _isLive = false);
      Get.back();
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryGreen = Color(0xFF039D55);
    return Scaffold(
      backgroundColor: const Color(0xFF0A0F0D),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF072518), Color(0xFF0A0F0D), Color(0xFF041A11)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 112,
                    height: 112,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: primaryGreen.withValues(alpha: 0.16),
                      border: Border.all(color: primaryGreen, width: 2.5),
                    ),
                    child: Icon(
                      _isLive ? Icons.sensors_rounded : Icons.videocam_rounded,
                      color: _isLive ? const Color(0xFFE11D48) : const Color(0xFF2EEB94),
                      size: 54,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _isLive ? 'DIFFUSION EN DIRECT' : 'Studio Direct SuperApp',
                    style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _isLive
                        ? 'Canal: ${_channelName ?? "live"}${_rtmpOrWsUrl != null ? "\n$_rtmpOrWsUrl" : ""}'
                        : 'Présentez vos produits à la caméra et vendez en direct',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => _isLive ? _endLive() : Get.back(),
                        icon: const Icon(Icons.close_rounded, color: Colors.white, size: 28),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: _isLive ? const Color(0xFFE11D48) : Colors.white12,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.circle,
                              size: 9,
                              color: _isLive ? Colors.white : const Color(0xFF2EEB94),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _isLive ? 'EN DIRECT' : 'PRÊT',
                              style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.62),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!_isLive) ...[
                          TextField(
                            controller: _titleCtrl,
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              labelText: 'Titre du Direct',
                              labelStyle: const TextStyle(color: Colors.white70),
                              prefixIcon: const Icon(Icons.mic_rounded, color: Color(0xFF2EEB94)),
                              filled: true,
                              fillColor: Colors.white.withValues(alpha: 0.08),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: ElevatedButton.icon(
                              onPressed: _starting ? null : _startLive,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryGreen,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              ),
                              icon: _starting
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                    )
                                  : const Icon(Icons.sensors_rounded),
                              label: const Text(
                                'Lancer le Direct maintenant',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                              ),
                            ),
                          ),
                        ] else ...[
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton.icon(
                              onPressed: _endLive,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFE11D48),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              ),
                              icon: const Icon(Icons.stop_circle_outlined),
                              label: const Text(
                                'Terminer le Direct',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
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
