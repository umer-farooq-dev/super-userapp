class LiveStreamPinnedItemModel {
  final int id;
  final String itemType;
  final int itemId;
  final double? pinnedPrice;
  final int sortOrder;

  const LiveStreamPinnedItemModel({
    required this.id,
    required this.itemType,
    required this.itemId,
    this.pinnedPrice,
    this.sortOrder = 0,
  });

  factory LiveStreamPinnedItemModel.fromJson(Map<String, dynamic> json) {
    return LiveStreamPinnedItemModel(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      itemType: json['item_type']?.toString() ?? 'item',
      itemId: int.tryParse(json['item_id']?.toString() ?? '') ?? 0,
      pinnedPrice: double.tryParse(json['pinned_price']?.toString() ?? ''),
      sortOrder: int.tryParse(json['sort_order']?.toString() ?? '') ?? 0,
    );
  }
}

class LiveStreamModel {
  final int id;
  final String hostType;
  final int hostId;
  final String title;
  final String channelName;
  final String? hlsUrl;
  final String status;
  final int viewerCount;
  final List<LiveStreamPinnedItemModel> pinnedItems;

  const LiveStreamModel({
    required this.id,
    required this.hostType,
    required this.hostId,
    required this.title,
    required this.channelName,
    this.hlsUrl,
    this.status = 'live',
    this.viewerCount = 0,
    this.pinnedItems = const [],
  });

  factory LiveStreamModel.fromJson(Map<String, dynamic> json) {
    final dynamic rawPinned = json['pinned_items'];
    return LiveStreamModel(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      hostType: json['host_type']?.toString() ?? 'user',
      hostId: int.tryParse(json['host_id']?.toString() ?? '') ?? 0,
      title: json['title']?.toString() ?? '',
      channelName: json['channel_name']?.toString() ?? '',
      hlsUrl: json['hls_url']?.toString(),
      status: json['status']?.toString() ?? 'live',
      viewerCount: int.tryParse(json['viewer_count']?.toString() ?? '') ?? 0,
      pinnedItems: rawPinned is List
          ? rawPinned
              .whereType<Map<String, dynamic>>()
              .map(LiveStreamPinnedItemModel.fromJson)
              .toList()
          : const [],
    );
  }
}

class ReelFeedItemModel {
  final int id;
  final String title;
  final String sellerName;
  final String videoUrl;
  final String? thumbnailUrl;
  final String? badgeText;
  final Map<String, String>? httpHeaders;
  final int? storeId;
  final double? priceXof;
  final int likeCount;
  final int favoriteCount;
  final int commentCount;
  final int shareCount;

  const ReelFeedItemModel({
    required this.id,
    required this.title,
    required this.sellerName,
    required this.videoUrl,
    this.thumbnailUrl,
    this.badgeText,
    this.httpHeaders,
    this.storeId,
    this.priceXof,
    this.likeCount = 0,
    this.favoriteCount = 0,
    this.commentCount = 0,
    this.shareCount = 0,
  });
}
