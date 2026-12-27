import 'package:flutter_test/flutter_test.dart';
import 'package:sixam_mart/common/models/config_model.dart';
import 'package:sixam_mart/features/voice_pack/domain/models/voice_pack_model.dart';
import 'package:sixam_mart/util/app_constants.dart';

void main() {
  test('SuperAppFeatures parses all dynamic Admin flags', () {
    final features = SuperAppFeatures.fromJson({
      'voice_first_ux': true,
      'c2c_classifieds': false,
      'live_selling': true,
      'escrow_enabled': true,
      'escrow_hold_hours': 72,
      'low_data_video': true,
      'voice_address_max_sec': 20,
      'quick_offer_enabled': false,
      'intercity_hub_enabled': true,
      'default_voice_lang': 'moore',
      'intro_video_enabled': true,
      'intro_video_url': 'https://marketapp.bazarsoftech.com/storage/app/public/superapp_intro/custom.mp4',
      'intro_audio_urls': {
        'fr': 'https://marketapp.bazarsoftech.com/storage/app/public/superapp_intro/fr.mp3',
        'moore': 'https://marketapp.bazarsoftech.com/storage/app/public/superapp_intro/moore.mp3',
      },
    });

    expect(features.voiceFirstUx, isTrue);
    expect(features.c2cClassifieds, isFalse);
    expect(features.escrowHoldHours, 72);
    expect(features.voiceAddressMaxSec, 20);
    expect(features.quickOfferEnabled, isFalse);
    expect(features.defaultVoiceLang, 'moore');
    expect(features.introVideoEnabled, isTrue);
    expect(features.introVideoUrl, contains('custom.mp4'));
    expect(features.introAudioUrls['moore'], contains('moore.mp3'));
  });

  test('VoicePackPrompt parses API payload cleanly', () {
    final prompt = VoicePackPrompt.fromJson({
      'id': 1,
      'prompt_key': 'onboarding.welcome',
      'scope': 'onboarding',
      'language': 'dioula',
      'title': 'Welcome Dioula',
      'audio_full_url': 'http://127.0.0.1:8000/storage/app/public/voice-packs/welcome.mp3',
      'duration_sec': 6,
      'version': 3,
    });

    expect(prompt.promptKey, 'onboarding.welcome');
    expect(prompt.language, 'dioula');
    expect(prompt.version, 3);
    expect(prompt.audioFullUrl, contains('welcome.mp3'));
  });

  test('AppConstants includes SuperApp name and French default language', () {
    expect(AppConstants.appName, 'SuperApp');
    expect(AppConstants.languages.first.languageCode, 'fr');
  });
}
