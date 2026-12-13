import 'package:flutter_test/flutter_test.dart';
import 'package:sixam_mart/features/reels/domain/models/live_stream_model.dart';

void main() {
  test('LiveStreamModel parses pinned items and HLS URL cleanly', () {
    final stream = LiveStreamModel.fromJson({
      'id': 4,
      'host_type': 'vendor',
      'host_id': 9,
      'title': 'Ouaga Flash Sale Live',
      'channel_name': 'superapp-live-abc',
      'hls_url': 'https://live.superapp.bf/hls/abc.m3u8',
      'status': 'live',
      'viewer_count': 125,
      'pinned_items': [
        {
          'id': 1,
          'item_type': 'classified',
          'item_id': 22,
          'pinned_price': 420000,
          'sort_order': 1,
        },
      ],
    });

    expect(stream.title, 'Ouaga Flash Sale Live');
    expect(stream.viewerCount, 125);
    expect(stream.hlsUrl, contains('.m3u8'));
    expect(stream.pinnedItems.first.pinnedPrice, 420000);
  });
}
