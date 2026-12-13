import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_image.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:video_player/video_player.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class HeaderVideoPlayer extends StatefulWidget {
  final String videoUrl;
  final String thumbnailUrl;
  final bool isDesktop;
  final VoidCallback? onFullscreenTap;
  const HeaderVideoPlayer({super.key, required this.videoUrl, required this.thumbnailUrl, required this.isDesktop, this.onFullscreenTap});

  static void pauseAll() => _HeaderVideoPlayerState.pauseAll();

  static void resumeAll() => _HeaderVideoPlayerState.resumeAll();

  static const double _muteButtonSize = 36;

  // How far up from the box's bottom the mute button reaches, for badges sharing its corner.
  static const double muteButtonSpace = Dimensions.paddingSizeDefault + _muteButtonSize + Dimensions.paddingSizeSmall;

  @override
  State<HeaderVideoPlayer> createState() => _HeaderVideoPlayerState();
}

class _HeaderVideoPlayerState extends State<HeaderVideoPlayer> {
  // Active header-video instances, so the carousel/fullscreen can pause/resume them.
  static final Set<_HeaderVideoPlayerState> _instances = <_HeaderVideoPlayerState>{};
  static void pauseAll() { for (final s in _instances.toList()) {
    s._pause();
  } }
  static void resumeAll() { for (final s in _instances.toList()) {
    s._resume();
  } }

  VideoPlayerController? _fileController;
  YoutubePlayerController? _ytController;
  bool _isYoutube = false;
  bool _ready = false;
  bool _hasError = false;
  bool _muted = true;

  @override
  void initState() {
    super.initState();
    _instances.add(this);
    _initialize();
  }

  Future<void> _initialize() async {
    final String? videoId = YoutubePlayerController.convertUrlToId(widget.videoUrl);
    if (videoId != null && videoId.isNotEmpty) {
      _isYoutube = true;
      _ytController = YoutubePlayerController.fromVideoId(
        videoId: videoId, autoPlay: true,
        params: const YoutubePlayerParams(mute: true, loop: true, showControls: true, showFullscreenButton: true),
      );
      _ytController!.setFullScreenListener(_onYoutubeFullScreen);
      if (!GetPlatform.isWeb) {
        // Lets the thumbnail show through until the player paints, instead of a white web view.
        _ytController!.webViewController.setBackgroundColor(Colors.transparent);
        // On phones the package's YoutubePlayer floats its web view above the whole screen, so the header hosts it and starts it here.
        _ytController!.init(); // ignore: invalid_use_of_internal_member
      }
      _ready = true;
      if (mounted) setState(() {});
      return;
    }

    try {
      _fileController = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl));
      await _fileController!.initialize();
      await _fileController!.setVolume(0); // start muted
      await _fileController!.setLooping(true);
      await _fileController!.play();
      _ready = true;
    } catch (_) {
      _hasError = true;
    }
    if (mounted) setState(() {});
  }

  void _pause() {
    _fileController?.pause();
    _ytController?.pauseVideo();
  }

  void _resume() {
    _fileController?.play();
    _ytController?.playVideo();
  }

  void _toggleMute() {
    setState(() => _muted = !_muted);
    if (_fileController != null) {
      _fileController!.setVolume(_muted ? 0 : 1);
    } else if (_ytController != null) {
      _muted ? _ytController!.mute() : _ytController!.unMute();
    }
  }

  void _onYoutubeFullScreen(bool isFullScreen) {
    if (!isFullScreen || widget.onFullscreenTap == null) return;
    // Open the in-app viewer instead of rotating the whole app to landscape fullscreen.
    _ytController!.exitFullScreen();
    widget.onFullscreenTap!();
  }

  @override
  void dispose() {
    _instances.remove(this);
    _fileController?.dispose();
    _ytController?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // A playing video repaints continuously. Without this boundary those repaints
    // dirty the enclosing SliverAppBar header layer — carousel, badges, the
    // not-available overlay and the collapsing title all repaint per video frame.
    // A file video paints with BoxFit.cover, so once it is initialised it fills the
    // box completely and the thumbnail beneath becomes a full-width bitmap blitted
    // under an opaque video on every frame. The YouTube web view is transparent until
    // the player paints, so there the thumbnail must stay underneath.
    final bool fileVideoCoversBox = !_isYoutube && !_hasError && (_fileController?.value.isInitialized ?? false);

    return RepaintBoundary(
      child: Stack(fit: StackFit.expand, children: <Widget>[
        // Thumbnail underneath so there's never a blank frame while the player warms up.
        if (!fileVideoCoversBox) _thumbnail(),
        if (!_hasError) _player(),
        if (_ready && !_hasError) Positioned(
          right: Dimensions.paddingSizeDefault,
          bottom: Dimensions.paddingSizeLarge,
          child: _MuteToggleButton(muted: _muted, onTap: _toggleMute),
        ),
      ]),
    );
  }

  Widget _thumbnail() {
    if (widget.thumbnailUrl.isEmpty) return Container(color: Colors.black);
    if (widget.thumbnailUrl.toLowerCase().endsWith('.svg')) {
      return SvgPicture.network(widget.thumbnailUrl, fit: BoxFit.cover);
    }
    return CustomImage(image: widget.thumbnailUrl, fit: BoxFit.cover, width: double.infinity, height: double.infinity);
  }

  Widget _player() {
    if (_isYoutube) {
      if (_ytController == null) return const SizedBox.shrink();
      if (GetPlatform.isWeb) return Center(child: YoutubePlayer(controller: _ytController!, autoFullScreen: false));
      // In the header's own tree, so it fills the box, takes its corners and stays under the close, heart and arrows.
      return WebViewWidget(controller: _ytController!.webViewController);
    }
    final VideoPlayerController? c = _fileController;
    if (c != null && c.value.isInitialized) {
      // Cover the header area like the thumbnail it replaces.
      return FittedBox(
        fit: BoxFit.cover,
        clipBehavior: Clip.hardEdge,
        child: SizedBox(width: c.value.size.width, height: c.value.size.height, child: VideoPlayer(c)),
      );
    }
    return const SizedBox.shrink();
  }
}

class _MuteToggleButton extends StatelessWidget {
  final bool muted;
  final VoidCallback onTap;
  const _MuteToggleButton({required this.muted, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: HeaderVideoPlayer._muteButtonSize, width: HeaderVideoPlayer._muteButtonSize,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.45),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withValues(alpha: 0.55), width: 1),
            boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 2))],
          ),
          child: Icon(muted ? Icons.volume_off_rounded : Icons.volume_up_rounded, color: Colors.white, size: 20),
        ),
      ),
    );
  }
}

// SUMMARY
// Header video for item sheets. Plays an uploaded file or a YouTube link muted and looping, filling its box
// over the thumbnail, with a mute toggle; YouTube's fullscreen button opens the caller's in-app viewer instead.
