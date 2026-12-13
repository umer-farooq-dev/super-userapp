import 'dart:math';

class PlacesSessionHelper {
  static final Random _random = Random.secure();

  static String? _token;

  static String? get current => _token;

  static String startOrCurrent() => _token ??= _newToken();

  static void end() => _token = null;

  static String _newToken() {
    final List<int> bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    // Version 4, variant 1 — the provider rejects a token that is not a valid UUID.
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final String hex = bytes.map((int b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }
}

// SUMMARY
// Holds the Places session token shared by one address search. Autocomplete starts or reuses the
// token for every keystroke of a search, place details sends the same one to close the session, and
// ending it means the next search starts a new billable session.
