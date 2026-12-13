import 'package:sixam_mart/features/address/domain/models/address_model.dart';

class PrescriptionRequestListModel {
  final List<PrescriptionRequestModel> requests;
  final int totalSize;
  final int offset;

  const PrescriptionRequestListModel({required this.requests, required this.totalSize, required this.offset});

  factory PrescriptionRequestListModel.fromJson(Map<String, dynamic> json) {
    final dynamic pagination = json['pagination'];
    return PrescriptionRequestListModel(
      requests: (json['data'] is List ? json['data'] as List : const [])
          .whereType<Map>()
          .map((Map request) => PrescriptionRequestModel.fromJson(Map<String, dynamic>.from(request)))
          .toList(),
      totalSize: pagination is Map ? int.tryParse('${pagination['total']}') ?? 0 : 0,
      offset: pagination is Map ? int.tryParse('${pagination['current_page']}') ?? 1 : 1,
    );
  }
}

class PrescriptionRequestModel {
  int? id;
  String? createdAt;
  String? orderType;
  String? deliveryType;
  AddressModel? deliveryAddress;
  List<String> attachmentFullUrls = [];
  List<PharmacyResponseModel> pharmacyResponses = [];

  PrescriptionRequestModel({this.id, this.createdAt, this.orderType, this.deliveryType, this.deliveryAddress,
    this.attachmentFullUrls = const [], this.pharmacyResponses = const [],
  });

  PrescriptionRequestModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    createdAt = json['created_at'];
    orderType = json['order_type'];
    deliveryType = json['delivery_type'];
    if (json['address'] is Map) {
      // The request keeps its coordinates beside the address rather than inside it.
      deliveryAddress = AddressModel.fromJson(<String, dynamic>{
        ...Map<String, dynamic>.from(json['address']),
        'latitude': json['latitude'],
        'longitude': json['longitude'],
      });
    }
    if (json['images'] is List) {
      attachmentFullUrls = (json['images'] as List).whereType<String>().toList();
    }
    if (json['offers'] is List) {
      pharmacyResponses = (json['offers'] as List)
          .whereType<Map>()
          .map((Map response) => PharmacyResponseModel.fromJson(Map<String, dynamic>.from(response)))
          .toList();
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['created_at'] = createdAt;
    data['order_type'] = orderType;
    data['delivery_type'] = deliveryType;
    data['address'] = deliveryAddress?.toJson();
    data['images'] = attachmentFullUrls;
    data['offers'] = pharmacyResponses.map((PharmacyResponseModel response) => response.toJson()).toList();
    return data;
  }
}

class PharmacyResponseModel {
  int? id;
  int? storeId;
  String? storeName;
  String? storeAddress;
  String? logoFullUrl;
  double? rating;
  double? deliveryFee;
  String? deliveryTime;
  int availableCount = 0;
  int unavailableCount = 0;
  List<PrescriptionItemModel> availableItems = [];
  List<PrescriptionItemModel> unavailableItems = [];

  PharmacyResponseModel({this.id, this.storeId, this.storeName, this.storeAddress, this.logoFullUrl, this.rating, this.deliveryFee,
    this.deliveryTime, this.availableItems = const [], this.unavailableItems = const [],
  });

  PharmacyResponseModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> store = json['store'] is Map ? Map<String, dynamic>.from(json['store']) : <String, dynamic>{};
    id = json['id'];
    storeId = store['id'];
    storeName = store['name'];
    storeAddress = store['address'];
    logoFullUrl = store['logo_full_url'];
    rating = double.tryParse('${store['avg_rating']}');
    deliveryFee = double.tryParse('${json['delivery_fee']}');
    deliveryTime = json['delivery_time']?.toString();
    availableItems = PrescriptionItemModel.listFromJson(json['available_items']);
    unavailableItems = PrescriptionItemModel.listFromJson(json['unavailable_items']);
    // The list card sends only counts; the offer details send the items themselves.
    availableCount = int.tryParse('${json['available_count']}') ?? availableItems.length;
    unavailableCount = int.tryParse('${json['unavailable_count']}') ?? unavailableItems.length;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['store'] = {'id': storeId, 'name': storeName, 'address': storeAddress, 'logo_full_url': logoFullUrl, 'avg_rating': rating};
    data['delivery_fee'] = deliveryFee;
    data['delivery_time'] = deliveryTime;
    data['available_count'] = availableCount;
    data['unavailable_count'] = unavailableCount;
    data['available_items'] = availableItems.map((PrescriptionItemModel item) => item.toJson()).toList();
    data['unavailable_items'] = unavailableItems.map((PrescriptionItemModel item) => item.toJson()).toList();
    return data;
  }
}

class PrescriptionItemModel {
  int? id;
  int? itemId;
  String? variant;
  String? name;
  String? imageFullUrl;
  double? price;
  double? originalPrice;
  String? unit;
  int? quantity;
  List<PrescriptionItemModel> alternatives = [];

  PrescriptionItemModel({this.id, this.itemId, this.variant, this.name, this.imageFullUrl,
    this.price, this.originalPrice, this.unit, this.quantity, this.alternatives = const [],
  });

  PrescriptionItemModel.fromJson(Map<String, dynamic> json) {
    // id is this offer line, which an order names; itemId is the catalogue medicine, null when the pharmacy typed the name.
    id = json['id'];
    itemId = json['item_id'];
    variant = json['variant']?.toString();
    name = json['name'];
    imageFullUrl = json['image_full_url'];
    price = double.tryParse('${json['price']}');
    originalPrice = double.tryParse('${json['base_price']}');
    unit = json['unit_type'];
    quantity = json['quantity'];
    alternatives = listFromJson(json['alternatives']);
  }

  static List<PrescriptionItemModel> listFromJson(dynamic json) {
    if (json is! List) return [];
    return json.whereType<Map>().map((Map item) => PrescriptionItemModel.fromJson(Map<String, dynamic>.from(item))).toList();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['item_id'] = itemId;
    data['variant'] = variant;
    data['name'] = name;
    data['image_full_url'] = imageFullUrl;
    data['price'] = price;
    data['base_price'] = originalPrice;
    data['unit_type'] = unit;
    data['quantity'] = quantity;
    data['alternatives'] = alternatives.map((PrescriptionItemModel item) => item.toJson()).toList();
    return data;
  }
}

// SUMMARY
// A page of the customer's prescription requests, and one request: its id, when it was created,
// how and where it is to be delivered, the prescription image URLs and the pharmacies that have responded. Each response
// is one pharmacy's offer: its name, address, logo, rating, delivery fee and time and item counts, and, from the offer
// details, the prescribed items (with the variant the pharmacy picked) it has and the ones it lacks with the alternatives it offers for each.
