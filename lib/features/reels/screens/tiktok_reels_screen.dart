import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sixam_mart/features/reels/controllers/live_stream_controller.dart';
import 'package:sixam_mart/features/reels/controllers/reels_controller.dart';
import 'package:sixam_mart/features/reels/domain/models/live_stream_model.dart';
import 'package:sixam_mart/features/reels/domain/models/reel_model.dart';
import 'package:sixam_mart/features/reels/screens/live_stream_viewer_screen.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/features/voice_pack/widgets/voice_speaker_button.dart';
import 'package:sixam_mart/util/app_constants.dart';
import 'package:video_player/video_player.dart';

class TikTokReelsScreen extends StatefulWidget {
  final List<ReelFeedItemModel> items;
  final VoidCallback? onVoiceChatTap;
  final void Function(ReelFeedItemModel item)? onBuyNowTap;

  const TikTokReelsScreen({
    super.key,
    this.items = const [],
    this.onVoiceChatTap,
    this.onBuyNowTap,
  });

  @override
  State<TikTokReelsScreen> createState() => _TikTokReelsScreenState();
}

class _TikTokReelsScreenState extends State<TikTokReelsScreen> {
  final PageController _pageController = PageController();
  int _activeTab = 0;

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<LiveStreamController>()) {
      Get.find<LiveStreamController>().loadActiveStreams();
    }
    if (widget.items.isEmpty && Get.isRegistered<ReelsController>()) {
      Get.find<ReelsController>().getReelsList(offset: 1);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool liveEnabled = Get.isRegistered<SplashController>()
        ? (Get.find<SplashController>().configModel?.superAppFeatures?.liveSelling ?? true)
        : true;
    final bool lowDataAllowed = Get.isRegistered<SplashController>()
        ? (Get.find<SplashController>().configModel?.superAppFeatures?.lowDataVideo ?? true)
        : true;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          if (_activeTab == 0)
            _buildForYouFeed()
          else
            _LiveNowGrid(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                    onPressed: () => Get.back(),
                  ),
                  const Spacer(),
                  _TabPill(
                    label: 'For You',
                    active: _activeTab == 0,
                    onTap: () => setState(() => _activeTab = 0),
                  ),
                  if (liveEnabled) ...[
                    const SizedBox(width: 16),
                    _TabPill(
                      label: 'live'.tr,
                      active: _activeTab == 1,
                      isLive: true,
                      onTap: () => setState(() => _activeTab = 1),
                    ),
                  ],
                  const Spacer(),
                  GetBuilder<LiveStreamController>(
                    builder: (ctrl) => Row(
                      children: [
                        if (lowDataAllowed)
                          InkWell(
                            onTap: ctrl.toggleLowDataMode,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: ctrl.lowDataMode ? const Color(0xFF10B981) : Colors.white24,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                ctrl.lowDataMode ? '360p' : 'HD',
                                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        IconButton(
                          icon: Icon(
                            ctrl.isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                            color: Colors.white,
                          ),
                          onPressed: ctrl.toggleMute,
                        ),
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

  Widget _buildForYouFeed() {
    if (widget.items.isNotEmpty) {
      return PageView.builder(
        controller: _pageController,
        scrollDirection: Axis.vertical,
        itemCount: widget.items.length,
        itemBuilder: (_, index) => _ReelSlide(
          item: widget.items[index],
          onVoiceChatTap: widget.onVoiceChatTap,
          onBuyNowTap: () => widget.onBuyNowTap?.call(widget.items[index]),
        ),
      );
    }

    if (!Get.isRegistered<ReelsController>()) {
      return _emptyReelsView();
    }

    return GetBuilder<ReelsController>(builder: (reelsCtrl) {
      final List<ReelModel>? raw = reelsCtrl.reelsList;
      if (raw == null && reelsCtrl.isLoading) {
        return const Center(child: CircularProgressIndicator(color: Colors.white));
      }
      final List<ReelFeedItemModel> mapped = (raw ?? [])
          .where((r) => (r.videoFullUrl ?? '').isNotEmpty)
          .map((r) => ReelFeedItemModel(
                id: r.reelId ?? 0,
                title: r.description ?? 'SuperApp Reel',
                sellerName: r.resolvedSubtitle,
                videoUrl: r.videoFullUrl!,
                likeCount: r.stats?.totalLikes ?? 0,
              ))
          .toList();

      if (mapped.isEmpty) {
        return _emptyReelsView();
      }

      return PageView.builder(
        controller: _pageController,
        scrollDirection: Axis.vertical,
        itemCount: mapped.length,
        itemBuilder: (_, index) => _ReelSlide(
          item: mapped[index],
          onVoiceChatTap: widget.onVoiceChatTap,
          onBuyNowTap: () => widget.onBuyNowTap?.call(mapped[index]),
        ),
      );
    });
  }

  Widget _emptyReelsView() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.video_collection_outlined, color: Colors.white54, size: 56),
          const SizedBox(height: 12),
          const Text('No Reels yet — check LIVE streams!', style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () => setState(() => _activeTab = 1),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE11D48)),
            child: const Text('Watch LIVE', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

class _TabPill extends StatelessWidget {
  final String label;
  final bool active;
  final bool isLive;
  final VoidCallback onTap;

  const _TabPill({required this.label, required this.active, this.isLive = false, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (isLive)
                Container(
                  width: 7,
                  height: 7,
                  margin: const EdgeInsets.only(right: 5),
                  decoration: const BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle),
                ),
              Text(
                label,
                style: TextStyle(
                  color: active ? Colors.white : Colors.white60,
                  fontSize: 16,
                  fontWeight: active ? FontWeight.w800 : FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Container(
            height: 2.5,
            width: active ? 28 : 0,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(2)),
          ),
        ],
      ),
    );
  }
}

class _ReelSlide extends StatefulWidget {
  final ReelFeedItemModel item;
  final VoidCallback? onVoiceChatTap;
  final VoidCallback? onBuyNowTap;

  const _ReelSlide({required this.item, this.onVoiceChatTap, this.onBuyNowTap});

  @override
  State<_ReelSlide> createState() => _ReelSlideState();
}

class _ReelSlideState extends State<_ReelSlide> {
  VideoPlayerController? _videoCtrl;
  bool _showHeart = false;

  @override
  void initState() {
    super.initState();
    if (widget.item.videoUrl.isNotEmpty) {
      _videoCtrl = VideoPlayerController.networkUrl(Uri.parse(widget.item.videoUrl))
        ..initialize().then((_) {
          if (!mounted) return;
          _videoCtrl?.setLooping(true);
          _videoCtrl?.play();
          setState(() {});
        });
    }
  }

  @override
  void dispose() {
    _videoCtrl?.dispose();
    super.dispose();
  }

  void _openCommentsSheet(BuildContext context, LiveStreamController ctrl) {
    final textCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF111827),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 16, right: 16, top: 16),
        child: GetBuilder<LiveStreamController>(
          builder: (c) {
            final comments = c.commentsFor(widget.item.id);
            return SizedBox(
              height: 360,
              child: Column(
                children: [
                  Text('${'comment'.tr} (${widget.item.commentCount + comments.length})',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                  const Divider(color: Colors.white24),
                  Expanded(
                    child: comments.isEmpty
                        ? const Center(child: Text('Be the first to comment', style: TextStyle(color: Colors.white54)))
                        : ListView.builder(
                            itemCount: comments.length,
                            itemBuilder: (_, i) => ListTile(
                              leading: const CircleAvatar(radius: 15, child: Icon(Icons.person, size: 16)),
                              title: Text(comments[i], style: const TextStyle(color: Colors.white)),
                            ),
                          ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: textCtrl,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: 'comment'.tr,
                            hintStyle: const TextStyle(color: Colors.white54),
                            border: const OutlineInputBorder(),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.send_rounded, color: Color(0xFF10B981)),
                        onPressed: () {
                          c.addComment(widget.item.id, textCtrl.text);
                          textCtrl.clear();
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return GetBuilder<LiveStreamController>(
      builder: (ctrl) {
        _videoCtrl?.setVolume(ctrl.isMuted ? 0 : 1);
        final bool liked = ctrl.isLiked(item.id);
        final bool faved = ctrl.isFavorited(item.id);
        final int totalComments = item.commentCount + ctrl.commentsFor(item.id).length;

        return GestureDetector(
          onDoubleTap: () {
            if (!liked) ctrl.toggleLike(item.id);
            setState(() => _showHeart = true);
            Future.delayed(const Duration(milliseconds: 650), () {
              if (mounted) setState(() => _showHeart = false);
            });
          },
          onTap: () {
            if (_videoCtrl == null) return;
            _videoCtrl!.value.isPlaying ? _videoCtrl!.pause() : _videoCtrl!.play();
          },
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (_videoCtrl != null && _videoCtrl!.value.isInitialized)
                FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: _videoCtrl!.value.size.width,
                    height: _videoCtrl!.value.size.height,
                    child: VideoPlayer(_videoCtrl!),
                  ),
                )
              else
                Container(
                  color: const Color(0xFF0F172A),
                  child: const Center(child: Icon(Icons.play_circle_outline_rounded, size: 72, color: Colors.white30)),
                ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.black45, Colors.transparent, Colors.transparent, Colors.black87],
                  ),
                ),
              ),
              if (_showHeart)
                const Center(child: Icon(Icons.favorite_rounded, color: Colors.redAccent, size: 110)),
              Positioned(
                right: 12,
                bottom: 96,
                child: Column(
                  children: [
                    _ActionRailButton(
                      icon: Icons.favorite_rounded,
                      color: liked ? Colors.redAccent : Colors.white,
                      label: '${item.likeCount + (liked ? 1 : 0)}',
                      onTap: () => ctrl.toggleLike(item.id),
                    ),
                    const SizedBox(height: 16),
                    _ActionRailButton(
                      icon: Icons.mode_comment_rounded,
                      color: Colors.white,
                      label: '$totalComments',
                      onTap: () => _openCommentsSheet(context, ctrl),
                    ),
                    const SizedBox(height: 16),
                    _ActionRailButton(
                      icon: Icons.bookmark_rounded,
                      color: faved ? Colors.amberAccent : Colors.white,
                      label: '${item.favoriteCount + (faved ? 1 : 0)}',
                      onTap: () => ctrl.toggleFavorite(item.id),
                    ),
                    const SizedBox(height: 16),
                    _ActionRailButton(
                      icon: Icons.share_rounded,
                      color: Colors.white,
                      label: '${item.shareCount}',
                      onTap: () => SharePlus.instance.share(
                        ShareParams(text: '${item.title}\n${AppConstants.baseUrl}/v/${item.id}'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const CircleAvatar(
                      radius: 20,
                      backgroundColor: Colors.black45,
                      child: VoiceSpeakerButton(promptKey: 'reels.guide', color: Colors.white),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 14,
                right: 84,
                bottom: 24,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (item.priceXof != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${item.priceXof!.toStringAsFixed(0)} FCFA',
                          style: const TextStyle(color: Color(0xFF022C22), fontWeight: FontWeight.w900, fontSize: 13),
                        ),
                      ),
                    Text('@${item.sellerName}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 4),
                    Text(item.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 14)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF10B981),
                            foregroundColor: const Color(0xFF022C22),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                          ),
                          onPressed: widget.onBuyNowTap,
                          icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                          label: Text('buy_now'.tr, style: const TextStyle(fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white70),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                          ),
                          onPressed: widget.onVoiceChatTap,
                          icon: const Icon(Icons.mic_none_rounded, size: 18),
                          label: const Text('Voice'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ActionRailButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  const _ActionRailButton({required this.icon, required this.color, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.black38,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white24),
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _LiveNowGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<LiveStreamController>(
      builder: (ctrl) {
        if (ctrl.isLoading) {
          return const Center(child: CircularProgressIndicator(color: Colors.white));
        }
        if (ctrl.streams.isEmpty) {
          return const Center(child: Text('No live streams right now', style: TextStyle(color: Colors.white70)));
        }
        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(14, 96, 14, 24),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.72,
          ),
          itemCount: ctrl.streams.length,
          itemBuilder: (_, index) {
            final stream = ctrl.streams[index];
            return InkWell(
              onTap: () => Get.to(() => LiveStreamViewerScreen(stream: stream)),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.redAccent.withValues(alpha: 0.6)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(color: Colors.redAccent, borderRadius: BorderRadius.circular(6)),
                          child: const Text('LIVE', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                        ),
                        const Spacer(),
                        const Icon(Icons.visibility, size: 14, color: Colors.white70),
                        const SizedBox(width: 3),
                        Text('${stream.viewerCount}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                      ],
                    ),
                    const Spacer(),
                    Text(stream.title, maxLines: 2, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(height: 4),
                    Text('${stream.pinnedItems.length} pinned items', style: const TextStyle(color: Color(0xFF34D399), fontSize: 12)),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
