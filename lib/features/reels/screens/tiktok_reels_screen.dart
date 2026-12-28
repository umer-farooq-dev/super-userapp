import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sixam_mart/api/api_client.dart';
import 'package:sixam_mart/features/chat/screens/conversation_screen.dart';
import 'package:sixam_mart/features/classifieds/controllers/classifieds_controller.dart';
import 'package:sixam_mart/features/classifieds/domain/models/classified_model.dart';
import 'package:sixam_mart/features/classifieds/screens/classified_screen.dart';
import 'package:sixam_mart/features/monetization/controllers/monetization_controller.dart';
import 'package:sixam_mart/features/monetization/domain/models/monetization_model.dart';
import 'package:sixam_mart/features/onboard/screens/onboarding_new_screen.dart';
import 'package:sixam_mart/features/reels/controllers/live_stream_controller.dart';
import 'package:sixam_mart/features/reels/controllers/reels_controller.dart';
import 'package:sixam_mart/features/reels/domain/models/live_stream_model.dart';
import 'package:sixam_mart/features/reels/domain/models/reel_model.dart';
import 'package:sixam_mart/features/reels/screens/live_stream_viewer_screen.dart';
import 'package:sixam_mart/features/reels/widgets/superapp_create_sheet.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/features/voice_pack/widgets/voice_speaker_button.dart';
import 'package:sixam_mart/helper/auth_helper.dart';
import 'package:sixam_mart/helper/route_helper.dart';
import 'package:sixam_mart/util/app_constants.dart';
import 'package:video_player/video_player.dart';

class TikTokReelsScreen extends StatefulWidget {
  final List<ReelFeedItemModel> items;
  final VoidCallback? onVoiceChatTap;
  final void Function(ReelFeedItemModel item)? onBuyNowTap;
  final bool embeddedInDashboard;
  final VoidCallback? onOpenBoutique;
  final ValueListenable<bool>? activeNotifier;

  const TikTokReelsScreen({
    super.key,
    this.items = const [],
    this.onVoiceChatTap,
    this.onBuyNowTap,
    this.embeddedInDashboard = false,
    this.onOpenBoutique,
    this.activeNotifier,
  });

  @override
  State<TikTokReelsScreen> createState() => _TikTokReelsScreenState();
}

class _TikTokReelsScreenState extends State<TikTokReelsScreen> with WidgetsBindingObserver {
  static const Color _superGreen = Color(0xFF039D55);
  static const Color _accentGreen = Color(0xFF2EEB94);

  final PageController _pageController = PageController();
  final ValueNotifier<bool> _feedActiveNotifier = ValueNotifier<bool>(true);
  int _activeTab = 0;
  int _visibleSlideIndex = 0;
  bool _notifierActive = true;
  bool _appResumed = true;
  bool _tickerActive = true;
  bool _navigatedAway = false;

  bool get _isFeedActive => _notifierActive && _appResumed && _tickerActive && !_navigatedAway && _activeTab == 0;

  void _syncFeedActive() {
    final bool next = _isFeedActive;
    if (_feedActiveNotifier.value != next) {
      _feedActiveNotifier.value = next;
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _notifierActive = widget.activeNotifier?.value ?? true;
    widget.activeNotifier?.addListener(_onNotifierChanged);
    _syncFeedActive();
    _loadAllFeedSources();
  }

  void _onNotifierChanged() {
    final bool next = widget.activeNotifier?.value ?? true;
    if (next != _notifierActive && mounted) {
      setState(() => _notifierActive = next);
    }
    _syncFeedActive();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool ticker = TickerMode.of(context);
    if (ticker != _tickerActive) {
      _tickerActive = ticker;
      _syncFeedActive();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final bool resumed = state == AppLifecycleState.resumed;
    if (resumed != _appResumed && mounted) {
      setState(() => _appResumed = resumed);
    }
    _syncFeedActive();
  }

  void _loadAllFeedSources() {
    if (Get.isRegistered<LiveStreamController>()) {
      Get.find<LiveStreamController>().loadActiveStreams();
    }
    if (widget.items.isEmpty) {
      if (Get.isRegistered<ReelsController>()) {
        Get.find<ReelsController>().getReelsList(offset: 1);
      }
      if (Get.isRegistered<ClassifiedsController>()) {
        Get.find<ClassifiedsController>().loadListings();
      }
      if (Get.isRegistered<MonetizationController>()) {
        Get.find<MonetizationController>().loadAds();
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.activeNotifier?.removeListener(_onNotifierChanged);
    _feedActiveNotifier.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _defaultBuyAction(ReelFeedItemModel item) {
    if (widget.onBuyNowTap != null) {
      widget.onBuyNowTap!(item);
      return;
    }
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF0A1F14),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)),
                ),
              ),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: _superGreen, borderRadius: BorderRadius.circular(8)),
                    child: Text(item.badgeText ?? 'VIDÉO',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 11)),
                  ),
                  if (item.priceXof != null) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: _accentGreen, borderRadius: BorderRadius.circular(8)),
                      child: Text('${item.priceXof!.toStringAsFixed(0)} FCFA',
                          style: const TextStyle(color: Color(0xFF022C22), fontWeight: FontWeight.w900, fontSize: 12)),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 10),
              Text('@${item.sellerName}',
                  style: const TextStyle(color: _accentGreen, fontWeight: FontWeight.w800, fontSize: 14)),
              const SizedBox(height: 4),
              Text(item.title,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _superGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      icon: const Icon(Icons.storefront_rounded, size: 19),
                      label: const Text('Commander / Boutique', style: TextStyle(fontWeight: FontWeight.w800)),
                      onPressed: () async {
                        Navigator.pop(ctx);
                        _navigatedAway = true;
                        _syncFeedActive();
                        if (item.storeId != null && item.storeId! > 0) {
                          await Get.toNamed(RouteHelper.getStoreRoute(
                            id: item.storeId,
                            page: 'store_new',
                            slug: 'store_${item.storeId}',
                          ));
                        } else if (item.badgeText == 'ANNONCE') {
                          await Get.to(() => const ClassifiedsScreen());
                        } else if (widget.onOpenBoutique != null) {
                          widget.onOpenBoutique!();
                        }
                        if (mounted) {
                          _navigatedAway = false;
                          _syncFeedActive();
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: _accentGreen),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    icon: const Icon(Icons.mic_rounded, size: 18, color: _accentGreen),
                    label: const Text('Audio'),
                    onPressed: () {
                      Navigator.pop(ctx);
                      _defaultVoiceAction();
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _defaultVoiceAction() async {
    if (widget.onVoiceChatTap != null) {
      widget.onVoiceChatTap!();
      return;
    }
    if (AuthHelper.isLoggedIn()) {
      _navigatedAway = true;
      _syncFeedActive();
      await Get.to(() => const ConversationScreen());
      if (mounted) {
        _navigatedAway = false;
        _syncFeedActive();
      }
      return;
    }
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF0A1F14),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  CircleAvatar(
                    backgroundColor: _superGreen,
                    child: Icon(Icons.mic_rounded, color: Colors.white),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Discussion Vocale avec le Vendeur',
                      style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Text(
                'Connectez-vous pour envoyer un message vocal ou négocier le prix directement avec le vendeur.',
                style: TextStyle(color: Colors.white70, fontSize: 13.5),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _superGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  icon: const Icon(Icons.login_rounded, size: 19),
                  label: const Text('Se connecter / S\'inscrire', style: TextStyle(fontWeight: FontWeight.w800)),
                  onPressed: () {
                    Navigator.pop(ctx);
                    Get.toNamed(RouteHelper.getSignInRoute(RouteHelper.main));
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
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
            _LiveNowGrid(embeddedInDashboard: widget.embeddedInDashboard),

          // Top TikTok Header Bar
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Row(
                children: [
                  if (!widget.embeddedInDashboard)
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                      onPressed: () => Get.back(),
                    )
                  else
                    GestureDetector(
                      onTap: () => Get.to(() => const OnBoardingNewScreen(fromProfileReplay: true)),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: _superGreen.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.play_circle_outline_rounded, color: Colors.white, size: 15),
                            SizedBox(width: 4),
                            Text(
                              'Intro',
                              style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800),
                            ),
                          ],
                        ),
                      ),
                    ),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(width: 8),
                          _TabPill(
                            label: 'Pour Toi',
                            active: _activeTab == 0,
                            onTap: () {
                              setState(() => _activeTab = 0);
                              _syncFeedActive();
                            },
                          ),
                          if (liveEnabled) ...[
                            const SizedBox(width: 14),
                            _TabPill(
                              label: 'EN DIRECT',
                              isLive: true,
                              active: _activeTab == 1,
                              onTap: () {
                                setState(() => _activeTab = 1);
                                _syncFeedActive();
                              },
                            ),
                          ],
                          if (widget.onOpenBoutique != null) ...[
                            const SizedBox(width: 14),
                            _TabPill(
                              label: 'Boutique',
                              active: false,
                              onTap: widget.onOpenBoutique!,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  GetBuilder<LiveStreamController>(
                    builder: (ctrl) => Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (lowDataAllowed)
                          GestureDetector(
                            onTap: ctrl.toggleLowDataMode,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: ctrl.lowDataMode ? _superGreen : Colors.white24,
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
                            size: 22,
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

          if (!widget.embeddedInDashboard)
            Positioned(
              bottom: 18,
              right: 16,
              child: FloatingActionButton.extended(
                backgroundColor: _superGreen,
                foregroundColor: Colors.white,
                onPressed: () => SuperAppCreateSheet.show(context),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Publier / Live', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ),
        ],
      ),
    );
  }

  String _buildReelStreamUrl(int reelId) {
    final String guestParam = !AuthHelper.isLoggedIn() && AuthHelper.getGuestId().isNotEmpty
        ? '&guest_id=${AuthHelper.getGuestId()}'
        : '';
    return '${AppConstants.baseUrl}${AppConstants.reelDetailsUri}?reel_id=$reelId&stream=1$guestParam';
  }

  Widget _buildForYouFeed() {
    if (widget.items.isNotEmpty) {
      return PageView.builder(
        controller: _pageController,
        scrollDirection: Axis.vertical,
        onPageChanged: (i) => setState(() => _visibleSlideIndex = i),
        itemCount: widget.items.length,
        itemBuilder: (_, index) => _ReelSlide(
          item: widget.items[index],
          isActive: index == _visibleSlideIndex,
          embeddedInDashboard: widget.embeddedInDashboard,
          onVoiceChatTap: _defaultVoiceAction,
          onBuyNowTap: () => _defaultBuyAction(widget.items[index]),
        ),
      );
    }

    if (!Get.isRegistered<ReelsController>()) {
      return _emptyReelsView();
    }

    return GetBuilder<ReelsController>(builder: (reelsCtrl) {
      final List<ReelModel>? raw = reelsCtrl.reelsList;
      if (raw == null && reelsCtrl.isLoading) {
        return const Center(child: CircularProgressIndicator(color: _accentGreen));
      }

      final Map<String, String>? headers = Get.isRegistered<ApiClient>()
          ? Map<String, String>.from(Get.find<ApiClient>().getHeader())
          : null;

      final List<ReelFeedItemModel> feed = <ReelFeedItemModel>[];

      // 1. Real Video Reels from server (streaming via details?reel_id=X&stream=1)
      for (final ReelModel r in (raw ?? <ReelModel>[])) {
        final int rid = r.reelId ?? 0;
        final String resolvedVideo = (r.videoFullUrl != null && r.videoFullUrl!.isNotEmpty)
            ? r.videoFullUrl!
            : (rid > 0 ? _buildReelStreamUrl(rid) : '');
        if (resolvedVideo.isEmpty && (r.thumbnailFullUrl ?? '').isEmpty) continue;
        feed.add(ReelFeedItemModel(
          id: rid,
          title: r.description ?? 'Offre Vidéo SuperApp',
          sellerName: r.resolvedSubtitle,
          videoUrl: resolvedVideo,
          thumbnailUrl: r.thumbnailFullUrl,
          httpHeaders: headers,
          storeId: r.storeId,
          badgeText: 'VIDÉO',
          likeCount: r.stats?.totalLikes ?? 12,
        ));
      }

      // 2. Interleave Classifieds posts (Photo/Voice listings) so users swipe posts & videos together
      if (Get.isRegistered<ClassifiedsController>()) {
        final List<ClassifiedListingModel> listings = Get.find<ClassifiedsController>().listings;
        for (final ClassifiedListingModel c in listings.take(6)) {
          feed.add(ReelFeedItemModel(
            id: 100000 + c.id,
            title: '${c.title}${c.description != null ? " — ${c.description}" : ""}',
            sellerName: c.addressText ?? 'Vendeur Burkina',
            videoUrl: c.videoFullUrl ?? '',
            thumbnailUrl: c.imagesFullUrl.isNotEmpty ? c.imagesFullUrl.first : null,
            priceXof: c.price,
            badgeText: c.isBoosted ? 'VEDETTE' : 'ANNONCE',
            likeCount: 18,
          ));
        }
      }

      // 3. Interleave Approved Sponsored Video Ads every few posts (skip unreachable sample URLs)
      if (Get.isRegistered<MonetizationController>()) {
        final List<SponsoredVideoAdModel> ads = Get.find<MonetizationController>().ads;
        for (final SponsoredVideoAdModel ad in ads.take(2)) {
          if (ad.videoUrl.isNotEmpty && !ad.videoUrl.contains('commondatastorage.googleapis.com')) {
            final int insertAt = feed.length >= 2 ? 2 : feed.length;
            feed.insert(
              insertAt,
              ReelFeedItemModel(
                id: 200000 + ad.id,
                title: ad.title,
                sellerName: 'Sponsorisé • SuperApp',
                videoUrl: ad.videoUrl,
                badgeText: 'SPONSORISÉ',
                likeCount: 45,
              ),
            );
          }
        }
      }

      if (feed.isEmpty) {
        return _emptyReelsView();
      }

      return RefreshIndicator(
        color: _superGreen,
        onRefresh: () async {
          await reelsCtrl.getReelsList(offset: 1);
          if (Get.isRegistered<LiveStreamController>()) {
            await Get.find<LiveStreamController>().loadActiveStreams();
          }
        },
        child: PageView.builder(
          controller: _pageController,
          scrollDirection: Axis.vertical,
          physics: const ClampingScrollPhysics(),
          onPageChanged: (i) => setState(() => _visibleSlideIndex = i),
          itemCount: feed.length,
          itemBuilder: (_, index) => _ReelSlide(
            item: feed[index],
            isActive: _isFeedActive && index == _visibleSlideIndex,
            feedActiveListenable: _feedActiveNotifier,
            embeddedInDashboard: widget.embeddedInDashboard,
            onVoiceChatTap: _defaultVoiceAction,
            onBuyNowTap: () => _defaultBuyAction(feed[index]),
          ),
        ),
      );
    });
  }

  Widget _emptyReelsView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.play_circle_fill_rounded, color: _accentGreen, size: 68),
            const SizedBox(height: 14),
            const Text(
              'Bienvenue sur le flux SuperApp !',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            const Text(
              'Regardez les ventes en direct ou publiez votre premier article avec votre voix.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: () => setState(() => _activeTab = 1),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE11D48),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  icon: const Icon(Icons.sensors_rounded, size: 18),
                  label: const Text('Voir les Directs', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
                ElevatedButton.icon(
                  onPressed: () => SuperAppCreateSheet.show(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _superGreen,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  icon: const Icon(Icons.add_a_photo_rounded, size: 18),
                  label: const Text('Publier / Live', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TabPill extends StatelessWidget {
  final String label;
  final bool active;
  final bool isLive;
  final VoidCallback onTap;

  const _TabPill({required this.label, required this.active, required this.onTap, this.isLive = false});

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
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(right: 5),
                  decoration: const BoxDecoration(color: Color(0xFFE11D48), shape: BoxShape.circle),
                ),
              Text(
                label,
                style: TextStyle(
                  color: active ? Colors.white : Colors.white70,
                  fontSize: 15,
                  fontWeight: active ? FontWeight.w800 : FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: 3,
            width: active ? 26 : 0,
            decoration: BoxDecoration(
              color: isLive ? const Color(0xFFE11D48) : const Color(0xFF2EEB94),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReelSlide extends StatefulWidget {
  final ReelFeedItemModel item;
  final bool isActive;
  final ValueListenable<bool>? feedActiveListenable;
  final bool embeddedInDashboard;
  final VoidCallback? onVoiceChatTap;
  final VoidCallback? onBuyNowTap;

  const _ReelSlide({
    required this.item,
    this.isActive = true,
    this.feedActiveListenable,
    this.embeddedInDashboard = false,
    this.onVoiceChatTap,
    this.onBuyNowTap,
  });

  @override
  State<_ReelSlide> createState() => _ReelSlideState();
}

class _ReelSlideState extends State<_ReelSlide> {
  static const Color _superGreen = Color(0xFF039D55);

  VideoPlayerController? _videoCtrl;
  bool _showHeart = false;
  bool _videoFailed = false;

  @override
  void initState() {
    super.initState();
    widget.feedActiveListenable?.addListener(_syncPlayback);
    _initVideo();
  }

  void _syncPlayback() {
    if (_videoCtrl == null || !_videoCtrl!.value.isInitialized) return;
    final bool shouldPlay = widget.isActive && (widget.feedActiveListenable?.value ?? true);
    if (shouldPlay && !_videoCtrl!.value.isPlaying) {
      _videoCtrl!.play();
    } else if (!shouldPlay && _videoCtrl!.value.isPlaying) {
      _videoCtrl!.pause();
    }
  }

  void _initVideo() {
    if (widget.item.videoUrl.isEmpty) return;
    _videoCtrl = VideoPlayerController.networkUrl(
      Uri.parse(widget.item.videoUrl),
      httpHeaders: widget.item.httpHeaders ?? const <String, String>{},
    )..initialize().then((_) {
        if (!mounted) return;
        _videoCtrl?.setLooping(true);
        _syncPlayback();
        setState(() {});
      }).catchError((_) {
        if (mounted) setState(() => _videoFailed = true);
      });
  }

  @override
  void didUpdateWidget(covariant _ReelSlide oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.feedActiveListenable != widget.feedActiveListenable) {
      oldWidget.feedActiveListenable?.removeListener(_syncPlayback);
      widget.feedActiveListenable?.addListener(_syncPlayback);
    }
    if (oldWidget.isActive != widget.isActive) {
      _syncPlayback();
    }
  }

  @override
  void dispose() {
    widget.feedActiveListenable?.removeListener(_syncPlayback);
    _videoCtrl?.dispose();
    super.dispose();
  }

  void _openCommentsSheet(BuildContext context, LiveStreamController ctrl) {
    final textCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0F1915),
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
                        ? const Center(child: Text('Soyez le premier à commenter', style: TextStyle(color: Colors.white54)))
                        : ListView.builder(
                            itemCount: comments.length,
                            itemBuilder: (_, i) => ListTile(
                              leading: const CircleAvatar(
                                radius: 15,
                                backgroundColor: _superGreen,
                                child: Icon(Icons.person, size: 16, color: Colors.white),
                              ),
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
                        icon: const Icon(Icons.send_rounded, color: Color(0xFF2EEB94)),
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
    final double bottomInfoOffset = widget.embeddedInDashboard ? 94 : 26;
    final double railBottomOffset = widget.embeddedInDashboard ? 94 : 96;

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
            if (_videoCtrl == null || !_videoCtrl!.value.isInitialized) return;
            _videoCtrl!.value.isPlaying ? _videoCtrl!.pause() : _videoCtrl!.play();
            setState(() {});
          },
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Backdrop: Thumbnail / Post Photo / Dark Emerald Canvas
              if (item.thumbnailUrl != null && item.thumbnailUrl!.isNotEmpty)
                Image.network(
                  item.thumbnailUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => _fallbackCanvas(item),
                )
              else
                _fallbackCanvas(item),

              // Active Video Layer
              if (_videoCtrl != null && _videoCtrl!.value.isInitialized && !_videoFailed)
                FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: _videoCtrl!.value.size.width,
                    height: _videoCtrl!.value.size.height,
                    child: VideoPlayer(_videoCtrl!),
                  ),
                ),

              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.black54, Colors.transparent, Colors.transparent, Colors.black87],
                    stops: [0.0, 0.22, 0.58, 1.0],
                  ),
                ),
              ),

              if (_videoCtrl != null && _videoCtrl!.value.isInitialized && !_videoCtrl!.value.isPlaying)
                const Center(
                  child: Icon(Icons.play_arrow_rounded, color: Colors.white70, size: 78),
                ),

              if (_showHeart)
                const Center(child: Icon(Icons.favorite_rounded, color: Color(0xFF2EEB94), size: 112)),

              // Right-hand TikTok Action Rail
              Positioned(
                right: 12,
                bottom: railBottomOffset,
                child: Column(
                  children: [
                    _ActionRailButton(
                      icon: Icons.favorite_rounded,
                      color: liked ? const Color(0xFFE11D48) : Colors.white,
                      label: '${item.likeCount + (liked ? 1 : 0)}',
                      onTap: () => ctrl.toggleLike(item.id),
                    ),
                    const SizedBox(height: 14),
                    _ActionRailButton(
                      icon: Icons.mode_comment_rounded,
                      color: Colors.white,
                      label: '$totalComments',
                      onTap: () => _openCommentsSheet(context, ctrl),
                    ),
                    const SizedBox(height: 14),
                    _ActionRailButton(
                      icon: Icons.bookmark_rounded,
                      color: faved ? const Color(0xFF2EEB94) : Colors.white,
                      label: '${item.favoriteCount + (faved ? 1 : 0)}',
                      onTap: () => ctrl.toggleFavorite(item.id),
                    ),
                    const SizedBox(height: 14),
                    _ActionRailButton(
                      icon: Icons.share_rounded,
                      color: Colors.white,
                      label: '${item.shareCount}',
                      onTap: () => SharePlus.instance.share(
                        ShareParams(text: '${item.title}\n${AppConstants.baseUrl}/v/${item.id}'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _superGreen.withValues(alpha: 0.85),
                        border: Border.all(color: Colors.white38),
                      ),
                      child: const VoiceSpeakerButton(promptKey: 'home_welcome', color: Colors.white, size: 20),
                    ),
                  ],
                ),
              ),

              // Bottom-left Seller, Price & Green CTA Buttons
              Positioned(
                left: 14,
                right: 82,
                bottom: bottomInfoOffset,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (item.badgeText != null)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            margin: const EdgeInsets.only(right: 8, bottom: 6),
                            decoration: BoxDecoration(
                              color: item.badgeText == 'SPONSORISÉ'
                                  ? const Color(0xFFD97706)
                                  : _superGreen,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              item.badgeText!,
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 10),
                            ),
                          ),
                        if (item.priceXof != null)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                            margin: const EdgeInsets.only(bottom: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2EEB94),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '${item.priceXof!.toStringAsFixed(0)} FCFA',
                              style: const TextStyle(color: Color(0xFF022C22), fontWeight: FontWeight.w900, fontSize: 12),
                            ),
                          ),
                      ],
                    ),
                    Text(
                      '@${item.sellerName}',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 13.5),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _superGreen,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                          ),
                          onPressed: widget.onBuyNowTap,
                          icon: const Icon(Icons.shopping_bag_rounded, size: 17),
                          label: Text('buy_now'.tr, style: const TextStyle(fontWeight: FontWeight.w800)),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.black38,
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Color(0xFF2EEB94), width: 1.3),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                          ),
                          onPressed: widget.onVoiceChatTap,
                          icon: const Icon(Icons.mic_rounded, color: Color(0xFF2EEB94), size: 17),
                          label: const Text('Audio', style: TextStyle(fontWeight: FontWeight.w700)),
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

  Widget _fallbackCanvas(ReelFeedItemModel item) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF06281A), Color(0xFF0A1410), Color(0xFF03170F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              item.videoUrl.isNotEmpty ? Icons.play_circle_outline_rounded : Icons.storefront_rounded,
              size: 74,
              color: const Color(0xFF2EEB94).withValues(alpha: 0.45),
            ),
            if (widget.item.videoUrl.isNotEmpty && !_videoFailed) ...[
              const SizedBox(height: 12),
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.2, color: Color(0xFF2EEB94)),
              ),
            ],
          ],
        ),
      ),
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
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: Colors.black45,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white24),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 3),
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _LiveNowGrid extends StatelessWidget {
  final bool embeddedInDashboard;
  const _LiveNowGrid({this.embeddedInDashboard = false});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<LiveStreamController>(
      builder: (ctrl) {
        if (ctrl.isLoading) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF2EEB94)));
        }
        if (ctrl.streams.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.sensors_off_rounded, color: Colors.white54, size: 54),
                const SizedBox(height: 10),
                const Text('Aucun Direct en cours', style: TextStyle(color: Colors.white70, fontSize: 16)),
                const SizedBox(height: 14),
                ElevatedButton.icon(
                  onPressed: () => SuperAppCreateSheet.show(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF039D55),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  icon: const Icon(Icons.sensors_rounded),
                  label: const Text('Lancer un Direct'),
                ),
              ],
            ),
          );
        }
        return GridView.builder(
          padding: EdgeInsets.fromLTRB(14, 96, 14, embeddedInDashboard ? 110 : 24),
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
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0A2E1E), Color(0xFF0F172A)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFF2EEB94).withValues(alpha: 0.5)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(color: const Color(0xFFE11D48), borderRadius: BorderRadius.circular(6)),
                          child: const Text('EN DIRECT', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                        ),
                        const Spacer(),
                        const Icon(Icons.visibility, size: 14, color: Colors.white70),
                        const SizedBox(width: 3),
                        Text('${stream.viewerCount}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                      ],
                    ),
                    const Spacer(),
                    const Center(
                      child: Icon(Icons.play_circle_fill_rounded, color: Color(0xFF2EEB94), size: 46),
                    ),
                    const Spacer(),
                    Text(
                      stream.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${stream.pinnedItems.length} articles épinglés',
                      style: const TextStyle(color: Color(0xFF2EEB94), fontSize: 12),
                    ),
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
