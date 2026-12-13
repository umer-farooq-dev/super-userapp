import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sixam_mart/api/api_client.dart';
import 'package:sixam_mart/features/chat/controllers/voice_chat_controller.dart';

void main() {
  test('VoiceChatController computes Quick-Offer discounts accurately', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final ctrl = VoiceChatController(
      apiClient: ApiClient(appBaseUrl: 'http://127.0.0.1:8000', sharedPreferences: prefs),
    );

    expect(ctrl.computeDiscountedOffer(10000, -10), 9000);
    expect(ctrl.computeDiscountedOffer(10000, -20), 8000);
    expect(ctrl.computeDiscountedOffer(500, -150), 0);
  });
}
