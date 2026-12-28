import 'dart:async';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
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
    text: 'live_default_title'.tr,
  );
  CameraController? _cameraCtrl;
  List<CameraDescription> _cameras = [];
  int _cameraIndex = 0;
  bool _cameraReady = false;
  bool _cameraDenied = false;
  bool _micMuted = false;

  bool _starting = false;
  bool _isLive = false;
  int? _activeStreamId;
  Timer? _liveTimer;
  int _liveSeconds = 0;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    final PermissionStatus camStatus = await Permission.camera.request();
    await Permission.microphone.request();
    if (!camStatus.isGranted) {
      if (mounted) setState(() => _cameraDenied = true);
      return;
    }
    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) return;
      final int frontIdx = _cameras.indexWhere((c) => c.lensDirection == CameraLensDirection.front);
      _cameraIndex = frontIdx >= 0 ? frontIdx : 0;
      await _startCameraController(_cameras[_cameraIndex]);
    } catch (_) {
      if (mounted) setState(() => _cameraReady = false);
    }
  }

  Future<void> _startCameraController(CameraDescription desc) async {
    await _cameraCtrl?.dispose();
    final CameraController ctrl = CameraController(
      desc,
      ResolutionPreset.medium,
      enableAudio: !_micMuted,
    );
    _cameraCtrl = ctrl;
    try {
      await ctrl.initialize();
      if (mounted) {
        setState(() {
          _cameraReady = true;
          _cameraDenied = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _cameraReady = false);
    }
  }

  Future<void> _flipCamera() async {
    if (_cameras.length < 2) return;
    _cameraIndex = (_cameraIndex + 1) % _cameras.length;
    setState(() => _cameraReady = false);
    await _startCameraController(_cameras[_cameraIndex]);
  }

  @override
  void dispose() {
    _liveTimer?.cancel();
    _cameraCtrl?.dispose();
    _titleCtrl.dispose();
    super.dispose();
  }

  String _formatElapsed(int totalSecs) {
    final int m = totalSecs ~/ 60;
    final int s = totalSecs % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  Future<void> _startLive() async {
    if (!AuthHelper.isLoggedIn()) {
      showCustomSnackBar('login_to_go_live'.tr, isError: false);
      Get.to(() => const SignInScreen(exitFromApp: false, backFromThis: true));
      return;
    }
    final String title = _titleCtrl.text.trim();
    if (title.isEmpty) {
      showCustomSnackBar('add_live_title'.tr);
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
        setState(() {
          _isLive = true;
          _activeStreamId = int.tryParse(stream?['id']?.toString() ?? '');
          _liveSeconds = 0;
        });
        _liveTimer?.cancel();
        _liveTimer = Timer.periodic(const Duration(seconds: 1), (_) {
          if (mounted) setState(() => _liveSeconds++);
        });
        if (Get.isRegistered<LiveStreamController>()) {
          Get.find<LiveStreamController>().loadActiveStreams();
        }
        showCustomSnackBar('you_are_live'.tr, isError: false);
      } else {
        setState(() {
          _isLive = true;
          _liveSeconds = 0;
        });
        _liveTimer?.cancel();
        _liveTimer = Timer.periodic(const Duration(seconds: 1), (_) {
          if (mounted) setState(() => _liveSeconds++);
        });
        showCustomSnackBar('live_studio_ready'.tr, isError: false);
      }
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  Future<void> _endLive() async {
    _liveTimer?.cancel();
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
          if (_cameraReady && _cameraCtrl != null && _cameraCtrl!.value.isInitialized)
            FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: _cameraCtrl!.value.previewSize?.height ?? 720,
                height: _cameraCtrl!.value.previewSize?.width ?? 1280,
                child: CameraPreview(_cameraCtrl!),
              ),
            )
          else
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
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: primaryGreen.withValues(alpha: 0.16),
                        border: Border.all(color: primaryGreen, width: 2.5),
                      ),
                      child: Icon(
                        _isLive ? Icons.sensors_rounded : Icons.videocam_rounded,
                        color: _isLive ? const Color(0xFFE11D48) : const Color(0xFF2EEB94),
                        size: 46,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      _isLive ? 'live_broadcast_title'.tr : 'live_studio_title'.tr,
                      style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 6),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                      child: Text(
                        _cameraDenied ? 'camera_perm_needed'.tr : 'live_studio_sub'.tr,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                    ),
                    if (_cameraDenied) ...[
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: _initCamera,
                        style: ElevatedButton.styleFrom(backgroundColor: primaryGreen, foregroundColor: Colors.white),
                        child: Text('allow_camera'.tr),
                      ),
                    ],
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
                      CircleAvatar(
                        backgroundColor: Colors.black45,
                        child: IconButton(
                          onPressed: () => _isLive ? _endLive() : Get.back(),
                          icon: const Icon(Icons.close_rounded, color: Colors.white),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (_cameras.length > 1)
                        CircleAvatar(
                          backgroundColor: Colors.black45,
                          child: IconButton(
                            onPressed: _flipCamera,
                            icon: const Icon(Icons.flip_camera_ios_rounded, color: Colors.white),
                          ),
                        ),
                      const SizedBox(width: 8),
                      CircleAvatar(
                        backgroundColor: Colors.black45,
                        child: IconButton(
                          onPressed: () => setState(() => _micMuted = !_micMuted),
                          icon: Icon(_micMuted ? Icons.mic_off_rounded : Icons.mic_rounded, color: Colors.white),
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: _isLive ? const Color(0xFFE11D48) : Colors.black54,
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
                              _isLive ? '${'go_live_badge'.tr}  ${_formatElapsed(_liveSeconds)}' : 'live_ready'.tr,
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
                      color: Colors.black.withValues(alpha: 0.65),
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
                              labelText: 'live_title_label'.tr,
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
                              label: Text(
                                'start_live_now'.tr,
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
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
                              label: Text(
                                'end_live_now'.tr,
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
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
