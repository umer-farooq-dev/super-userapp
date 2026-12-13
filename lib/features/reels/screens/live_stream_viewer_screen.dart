import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sixam_mart/features/reels/domain/models/live_stream_model.dart';
import 'package:sixam_mart/util/app_constants.dart';

class LiveStreamViewerScreen extends StatelessWidget {
  final LiveStreamModel stream;
  final void Function(LiveStreamPinnedItemModel item)? onBuyPinnedTap;

  const LiveStreamViewerScreen({
    super.key,
    required this.stream,
    this.onBuyPinnedTap,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            color: const Color(0xFF0F172A),
            child: const Center(
              child: Icon(Icons.live_tv_rounded, size: 80, color: Colors.white24),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: Colors.redAccent, borderRadius: BorderRadius.circular(20)),
                        child: const Text('LIVE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(20)),
                        child: Text('${stream.viewerCount} viewers', style: const TextStyle(color: Colors.white)),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.share_rounded, color: Colors.white),
                        onPressed: () => SharePlus.instance.share(
                          ShareParams(text: '${stream.title}\n${AppConstants.baseUrl}/l/${stream.id}'),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, color: Colors.white),
                        onPressed: () => Get.back(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(stream.title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  const Spacer(),
                  if (stream.pinnedItems.isNotEmpty) ...[
                    const Text('Pinned Products', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 92,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: stream.pinnedItems.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 10),
                        itemBuilder: (_, i) {
                          final item = stream.pinnedItems[i];
                          return Container(
                            width: 210,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text('${item.itemType.toUpperCase()} #${item.itemId}',
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                      if (item.pinnedPrice != null)
                                        Text('${item.pinnedPrice!.toStringAsFixed(0)} FCFA',
                                            style: const TextStyle(color: Color(0xFF059669), fontWeight: FontWeight.w900)),
                                    ],
                                  ),
                                ),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF10B981),
                                    foregroundColor: const Color(0xFF022C22),
                                    padding: const EdgeInsets.symmetric(horizontal: 10),
                                  ),
                                  onPressed: () => onBuyPinnedTap?.call(item),
                                  child: Text('buy_now'.tr, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
