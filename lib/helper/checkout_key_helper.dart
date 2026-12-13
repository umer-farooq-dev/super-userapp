import 'dart:math';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sixam_mart/api/api_client.dart';
import 'package:sixam_mart/util/app_constants.dart';

class CheckoutKeyHelper {
  static final Random _random = Random.secure();

  static String get key {
    final SharedPreferences prefs = Get.find<SharedPreferences>();
    final String stored = prefs.getString(AppConstants.checkoutKeyPref) ?? '';
    if(stored.isNotEmpty) {
      return stored;
    }
    final String fresh = _newKey();
    prefs.setString(AppConstants.checkoutKeyPref, fresh);
    return fresh;
  }

  static Future<void> reset() async {
    await Get.find<SharedPreferences>().remove(AppConstants.checkoutKeyPref);
  }

  // Copied, never the live map: getHeader hands out the shared headers by reference, and a key
  // written into those would ride along on every other request the app makes.
  static Map<String, String> headersOf(ApiClient apiClient) {
    final Map<String, String> headers = Map<String, String>.from(apiClient.getHeader());
    headers[AppConstants.checkoutKeyHeader] = key;
    return headers;
  }

  static String _newKey() {
    final List<int> bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    // Version 4, variant 1.
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final String hex = bytes.map((int b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }
}

// SUMMARY
// The checkout key that scopes this install's rental cart draft on the server. Mints one on first
// use and keeps it in shared preferences, clears it when the account behind it changes, and builds
// the request headers that carry it.
