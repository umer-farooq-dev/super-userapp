import 'package:audioplayers/audioplayers.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/api/api_client.dart';
import 'package:sixam_mart/util/app_constants.dart';

class VoiceChatController extends GetxController implements GetxService {
  final ApiClient apiClient;
  AudioPlayer? _player;
  AudioPlayer get _audioPlayer => _player ??= AudioPlayer();

  VoiceChatController({required this.apiClient});

  bool _isSending = false;
  String? _playingUrl;

  bool get isSending => _isSending;
  String? get playingUrl => _playingUrl;

  double computeDiscountedOffer(double basePrice, int percent) {
    final double factor = 1 + (percent / 100.0);
    final double value = basePrice * factor;
    return value < 0 ? 0 : value.roundToDouble();
  }

  Future<bool> sendVoiceNote({
    required int conversationId,
    required MultipartBody voiceFile,
    int durationSec = 10,
    int? classifiedListingId,
  }) async {
    _isSending = true;
    update();

    final Response response = await apiClient.postMultipartData(
      AppConstants.sendVoiceMessageUri,
      {
        'conversation_id': conversationId.toString(),
        'voice_duration_sec': durationSec.toString(),
        if (classifiedListingId != null) 'classified_listing_id': classifiedListingId.toString(),
      },
      [voiceFile],
    );

    _isSending = false;
    update();
    return response.statusCode == 200;
  }

  Future<bool> sendQuickOffer({
    required int conversationId,
    required double offerAmount,
    int? offerPercent,
    int? classifiedListingId,
  }) async {
    _isSending = true;
    update();

    final Response response = await apiClient.postData(AppConstants.sendOfferUri, {
      'conversation_id': conversationId,
      'offer_amount': offerAmount,
      'offer_percent': ?offerPercent,
      'classified_listing_id': ?classifiedListingId,
    });

    _isSending = false;
    update();
    return response.statusCode == 200;
  }

  Future<bool> respondOffer({
    required int messageId,
    required bool accept,
  }) async {
    final Response response = await apiClient.postData(
      '${AppConstants.respondOfferUri}$messageId',
      {'offer_status': accept ? 'accepted' : 'rejected'},
    );
    return response.statusCode == 200;
  }

  Future<void> togglePlayVoice(String url) async {
    if (_playingUrl == url) {
      await _player?.stop();
      _playingUrl = null;
      update();
      return;
    }

    _playingUrl = url;
    update();
    await _audioPlayer.stop();
    await _audioPlayer.play(UrlSource(url));
    _audioPlayer.onPlayerComplete.first.then((_) {
      if (_playingUrl == url) {
        _playingUrl = null;
        update();
      }
    });
  }

  Future<bool> uploadVoiceAddress({
    required int addressId,
    required MultipartBody voiceFile,
    required int durationSec,
  }) async {
    _isSending = true;
    update();

    final Response response = await apiClient.postMultipartData(
      '${AppConstants.voiceAddressUri}$addressId',
      {'voice_direction_sec': durationSec.toString()},
      [voiceFile],
    );

    _isSending = false;
    update();
    return response.statusCode == 200;
  }

  @override
  void onClose() {
    _player?.dispose();
    super.onClose();
  }
}
