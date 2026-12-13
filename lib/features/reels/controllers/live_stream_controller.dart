import 'package:get/get.dart';
import 'package:sixam_mart/api/api_client.dart';
import 'package:sixam_mart/features/reels/domain/models/live_stream_model.dart';
import 'package:sixam_mart/util/app_constants.dart';

class LiveStreamController extends GetxController implements GetxService {
  final ApiClient apiClient;
  LiveStreamController({required this.apiClient});

  List<LiveStreamModel> _streams = [];
  bool _isLoading = false;
  bool _isMuted = false;
  bool _lowDataMode = true;
  String _provider = 'livekit_self_hosted';
  String _wsUrl = '';
  int _maxPinnedItems = 10;

  final Set<int> _likedReelIds = {};
  final Set<int> _favoriteReelIds = {};
  final Map<int, List<String>> _commentsByReel = {};

  List<LiveStreamModel> get streams => _streams;
  bool get isLoading => _isLoading;
  bool get isMuted => _isMuted;
  bool get lowDataMode => _lowDataMode;
  String get provider => _provider;
  String get wsUrl => _wsUrl;
  int get maxPinnedItems => _maxPinnedItems;

  bool isLiked(int reelId) => _likedReelIds.contains(reelId);
  bool isFavorited(int reelId) => _favoriteReelIds.contains(reelId);
  List<String> commentsFor(int reelId) => _commentsByReel[reelId] ?? const [];

  void toggleMute() {
    _isMuted = !_isMuted;
    update();
  }

  void toggleLowDataMode() {
    _lowDataMode = !_lowDataMode;
    update();
  }

  void toggleLike(int reelId) {
    if (!_likedReelIds.remove(reelId)) {
      _likedReelIds.add(reelId);
    }
    update();
  }

  void toggleFavorite(int reelId) {
    if (!_favoriteReelIds.remove(reelId)) {
      _favoriteReelIds.add(reelId);
    }
    update();
  }

  void addComment(int reelId, String text) {
    final String clean = text.trim();
    if (clean.isEmpty) return;
    _commentsByReel.putIfAbsent(reelId, () => []).insert(0, clean);
    update();
  }

  Future<void> loadLiveConfig() async {
    final Response response = await apiClient.getData(AppConstants.liveStreamsConfigUri);
    if (response.statusCode == 200 && response.body is Map) {
      final dynamic content = response.body['content'] ?? response.body;
      if (content is Map) {
        _provider = content['provider']?.toString() ?? _provider;
        _wsUrl = content['ws_url']?.toString() ?? '';
        _maxPinnedItems = int.tryParse(content['max_pinned_items']?.toString() ?? '') ?? 10;
      }
    }
    update();
  }

  Future<void> loadActiveStreams({int? zoneId}) async {
    _isLoading = true;
    update();

    final String query = zoneId != null ? '?zone_id=$zoneId' : '';
    final Response response = await apiClient.getData('${AppConstants.liveStreamsUri}$query');
    if (response.statusCode == 200 && response.body is Map) {
      final dynamic content = response.body['content'] ?? response.body;
      final dynamic list = content is Map ? content['streams'] : null;
      if (list is List) {
        _streams = list
            .whereType<Map<String, dynamic>>()
            .map(LiveStreamModel.fromJson)
            .toList();
      }
    }

    _isLoading = false;
    update();
  }
}
