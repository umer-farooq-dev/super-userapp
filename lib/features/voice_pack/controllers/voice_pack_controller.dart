import 'package:audioplayers/audioplayers.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/api/api_client.dart';
import 'package:sixam_mart/features/voice_pack/domain/models/voice_pack_model.dart';
import 'package:sixam_mart/util/app_constants.dart';

class VoicePackController extends GetxController implements GetxService {
  final ApiClient apiClient;
  final AudioPlayer _player = AudioPlayer();

  VoicePackController({required this.apiClient});

  String _activeLang = 'fr';
  int _packVersion = 0;
  final Map<String, VoicePackPrompt> _promptsByKey = {};
  bool _isLoading = false;
  String? _playingKey;

  String get activeLang => _activeLang;
  int get packVersion => _packVersion;
  bool get isLoading => _isLoading;
  String? get playingKey => _playingKey;

  Future<void> loadVoicePack({String? lang, String? scope}) async {
    _isLoading = true;
    update();

    final String targetLang = (lang ?? _activeLang).trim().isEmpty ? 'fr' : (lang ?? _activeLang);
    String uri = '${AppConstants.voicePacksUri}?lang=$targetLang';
    if (scope != null && scope.isNotEmpty) {
      uri = '$uri&scope=$scope';
    }

    final Response response = await apiClient.getData(uri);
    if (response.statusCode == 200 && response.body is Map) {
      final dynamic content = response.body['content'] ?? response.body;
      if (content is Map) {
        _activeLang = targetLang;
        _packVersion = int.tryParse(content['pack_version']?.toString() ?? '') ?? 0;
        _promptsByKey.clear();
        final dynamic list = content['prompts'];
        if (list is List) {
          for (final item in list) {
            if (item is Map<String, dynamic>) {
              final prompt = VoicePackPrompt.fromJson(item);
              if (prompt.promptKey.isNotEmpty) {
                _promptsByKey[prompt.promptKey] = prompt;
              }
            }
          }
        }
      }
    }

    _isLoading = false;
    update();
  }

  bool hasPrompt(String key) {
    final String? url = _promptsByKey[key]?.audioFullUrl;
    return url != null && url.isNotEmpty;
  }

  Future<void> playPrompt(String key) async {
    final VoicePackPrompt? prompt = _promptsByKey[key];
    if (prompt == null || prompt.audioFullUrl == null || prompt.audioFullUrl!.isEmpty) {
      return;
    }

    if (_playingKey == key) {
      await _player.stop();
      _playingKey = null;
      update();
      return;
    }

    _playingKey = key;
    update();
    await _player.stop();
    await _player.play(UrlSource(prompt.audioFullUrl!));
    _player.onPlayerComplete.first.then((_) {
      if (_playingKey == key) {
        _playingKey = null;
        update();
      }
    });
  }

  @override
  void onClose() {
    _player.dispose();
    super.onClose();
  }
}
