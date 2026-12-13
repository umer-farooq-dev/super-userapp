import 'package:sixam_mart/api/json_reader.dart';
class TaxiVendorModel {
  int? id;
  String? name;
  String? phone;
  String? email;
  String? logo;
  String? latitude;
  String? longitude;
  String? address;
  int? minimumOrder;
  bool? scheduleOrder;
  int? status;
  int? vendorId;
  String? createdAt;
  String? updatedAt;
  bool? freeDelivery;
  String? coverPhoto;
  bool? delivery;
  bool? takeAway;
  bool? itemSection;
  double? tax;
  int? zoneId;
  bool? reviewsSection;
  bool? active;
  String? offDay;
  int? selfDeliverySystem;
  bool? posSystem;
  int? minimumShippingCharge;
  String? deliveryTime;
  int? veg;
  int? nonVeg;
  int? orderCount;
  int? totalOrder;
  int? moduleId;
  int? orderPlaceToScheduleInterval;
  int? featured;
  int? perKmShippingCharge;
  bool? prescriptionOrder;
  String? slug;
  int? announcement;
  String? announcementMessage;
  String? storeBusinessModel;
  bool? isRecommended;
  int? minimumStockForWarning;
  bool? halalTagStatus;
  int? extraPackagingAmount;
  List<int>? ratings;
  double? avgRating;
  int? ratingCount;
  double? positiveRating;
  String? currentOpeningTime;
  bool? gstStatus;
  String? gstCode;
  String? logoFullUrl;
  String? coverPhotoFullUrl;
  Discount? discount;
  List<Translations>? translations;
  List<Storage>? storage;
  Module? module;
  List<Schedules>? schedules;
  int? verifiedSeller;

  TaxiVendorModel(
      {this.id,
        this.name,
        this.phone,
        this.email,
        this.logo,
        this.latitude,
        this.longitude,
        this.address,
        this.minimumOrder,
        this.scheduleOrder,
        this.status,
        this.vendorId,
        this.createdAt,
        this.updatedAt,
        this.freeDelivery,
        this.coverPhoto,
        this.delivery,
        this.takeAway,
        this.itemSection,
        this.tax,
        this.zoneId,
        this.reviewsSection,
        this.active,
        this.offDay,
        this.selfDeliverySystem,
        this.posSystem,
        this.minimumShippingCharge,
        this.deliveryTime,
        this.veg,
        this.nonVeg,
        this.orderCount,
        this.totalOrder,
        this.moduleId,
        this.orderPlaceToScheduleInterval,
        this.featured,
        this.perKmShippingCharge,
        this.prescriptionOrder,
        this.slug,
        this.announcement,
        this.announcementMessage,
        this.storeBusinessModel,
        this.isRecommended,
        this.minimumStockForWarning,
        this.halalTagStatus,
        this.extraPackagingAmount,
        this.ratings,
        this.avgRating,
        this.ratingCount,
        this.positiveRating,
        this.currentOpeningTime,
        this.gstStatus,
        this.gstCode,
        this.logoFullUrl,
        this.coverPhotoFullUrl,
        this.discount,
        this.translations,
        this.storage,
        this.module,
        this.schedules,
        this.verifiedSeller});

  TaxiVendorModel.fromJson(Map<String, dynamic> json) {
    id = JsonReader.toInt(json['id']);
    name = json['name'];
    phone = json['phone'];
    email = json['email'];
    logo = json['logo'];
    latitude = json['latitude'];
    longitude = json['longitude'];
    address = json['address'];
    minimumOrder = JsonReader.toInt(json['minimum_order']);
    scheduleOrder = json['schedule_order'];
    status = JsonReader.toInt(json['status']);
    vendorId = JsonReader.toInt(json['vendor_id']);
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    freeDelivery = json['free_delivery'];
    coverPhoto = json['cover_photo'];
    delivery = json['delivery'];
    takeAway = json['take_away'];
    itemSection = json['item_section'];
    tax = JsonReader.toDouble(json['tax']);
    zoneId = JsonReader.toInt(json['zone_id']);
    reviewsSection = json['reviews_section'];
    active = json['active'];
    offDay = json['off_day'];
    selfDeliverySystem = JsonReader.toInt(json['self_delivery_system']);
    posSystem = json['pos_system'];
    minimumShippingCharge = JsonReader.toInt(json['minimum_shipping_charge']);
    deliveryTime = json['delivery_time'];
    veg = JsonReader.toInt(json['veg']);
    nonVeg = JsonReader.toInt(json['non_veg']);
    orderCount = JsonReader.toInt(json['order_count']);
    totalOrder = JsonReader.toInt(json['total_order']);
    moduleId = JsonReader.toInt(json['module_id']);
    orderPlaceToScheduleInterval = JsonReader.toInt(json['order_place_to_schedule_interval']);
    featured = JsonReader.toInt(json['featured']);
    perKmShippingCharge = JsonReader.toInt(json['per_km_shipping_charge']);
    prescriptionOrder = json['prescription_order'];
    slug = json['slug'];
    announcement = JsonReader.toInt(json['announcement']);
    announcementMessage = json['announcement_message'];
    storeBusinessModel = json['store_business_model'];
    isRecommended = json['is_recommended'];
    minimumStockForWarning = JsonReader.toInt(json['minimum_stock_for_warning']);
    halalTagStatus = json['halal_tag_status'];
    extraPackagingAmount = JsonReader.toInt(json['extra_packaging_amount']);
    ratings = JsonReader.toIntList(json['ratings']);
    avgRating = JsonReader.toDouble(json['avg_rating']);
    // This endpoint leaves rating_count at zero however many reviews a provider has; the star
    // breakdown beside it is the real tally, so it stands in whenever the count says nothing.
    final int sentRatingCount = JsonReader.toInt(json['rating_count']) ?? 0;
    ratingCount = sentRatingCount > 0
        ? sentRatingCount : ratings!.fold<int>(0, (int total, int count) => total + count);
    positiveRating = JsonReader.toDouble(json['positive_rating']);
    currentOpeningTime = json['current_opening_time'];
    gstStatus = json['gst_status'];
    gstCode = json['gst_code'];
    logoFullUrl = json['logo_full_url'];
    coverPhotoFullUrl = json['cover_photo_full_url'];
    discount = json['discount'] != null
        ? Discount.fromJson(json['discount'])
        : null;
    if (json['translations'] != null) {
      translations = <Translations>[];
      json['translations'].forEach((v) {
        translations!.add(Translations.fromJson(v));
      });
    }
    if (json['storage'] != null) {
      storage = <Storage>[];
      json['storage'].forEach((v) {
        storage!.add(Storage.fromJson(v));
      });
    }
    module = json['module'] != null ? Module.fromJson(json['module']) : null;
    if (json['schedules'] != null) {
      schedules = <Schedules>[];
      json['schedules'].forEach((v) {
        schedules!.add(Schedules.fromJson(v));
      });
    }
    verifiedSeller = JsonReader.toInt(json['verified_seller']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['phone'] = phone;
    data['email'] = email;
    data['logo'] = logo;
    data['latitude'] = latitude;
    data['longitude'] = longitude;
    data['address'] = address;
    data['minimum_order'] = minimumOrder;
    data['schedule_order'] = scheduleOrder;
    data['status'] = status;
    data['vendor_id'] = vendorId;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['free_delivery'] = freeDelivery;
    data['cover_photo'] = coverPhoto;
    data['delivery'] = delivery;
    data['take_away'] = takeAway;
    data['item_section'] = itemSection;
    data['tax'] = tax;
    data['zone_id'] = zoneId;
    data['reviews_section'] = reviewsSection;
    data['active'] = active;
    data['off_day'] = offDay;
    data['self_delivery_system'] = selfDeliverySystem;
    data['pos_system'] = posSystem;
    data['minimum_shipping_charge'] = minimumShippingCharge;
    data['delivery_time'] = deliveryTime;
    data['veg'] = veg;
    data['non_veg'] = nonVeg;
    data['order_count'] = orderCount;
    data['total_order'] = totalOrder;
    data['module_id'] = moduleId;
    data['order_place_to_schedule_interval'] =
        orderPlaceToScheduleInterval;
    data['featured'] = featured;
    data['per_km_shipping_charge'] = perKmShippingCharge;
    data['prescription_order'] = prescriptionOrder;
    data['slug'] = slug;
    data['announcement'] = announcement;
    data['announcement_message'] = announcementMessage;
    data['store_business_model'] = storeBusinessModel;
    data['is_recommended'] = isRecommended;
    data['minimum_stock_for_warning'] = minimumStockForWarning;
    data['halal_tag_status'] = halalTagStatus;
    data['extra_packaging_amount'] = extraPackagingAmount;
    data['ratings'] = ratings;
    data['avg_rating'] = avgRating;
    data['rating_count'] = ratingCount;
    data['positive_rating'] = positiveRating;
    data['current_opening_time'] = currentOpeningTime;
    data['gst_status'] = gstStatus;
    data['gst_code'] = gstCode;
    data['logo_full_url'] = logoFullUrl;
    data['cover_photo_full_url'] = coverPhotoFullUrl;
    if (discount != null) {
      data['discount'] = discount!.toJson();
    }
    if (translations != null) {
      data['translations'] = translations!.map((v) => v.toJson()).toList();
    }
    if (storage != null) {
      data['storage'] = storage!.map((v) => v.toJson()).toList();
    }
    if (module != null) {
      data['module'] = module!.toJson();
    }
    if (schedules != null) {
      data['schedules'] = schedules!.map((v) => v.toJson()).toList();
    }
    data['verified_seller'] = verifiedSeller;
    return data;
  }
}

class Discount {
  int? id;
  String? startDate;
  String? endDate;
  String? startTime;
  String? endTime;
  double? minPurchase;
  double? maxDiscount;
  double? discount;
  String? discountType;
  int? storeId;
  String? createdAt;
  String? updatedAt;

  Discount(
      {this.id,
        this.startDate,
        this.endDate,
        this.startTime,
        this.endTime,
        this.minPurchase,
        this.maxDiscount,
        this.discount,
        this.discountType,
        this.storeId,
        this.createdAt,
        this.updatedAt});

  Discount.fromJson(Map<String, dynamic> json) {
    id = JsonReader.toInt(json['id']);
    startDate = json['start_date'];
    endDate = json['end_date'];
    startTime = json['start_time'];
    endTime = json['end_time'];
    minPurchase = JsonReader.toDouble(json['min_purchase']);
    maxDiscount = JsonReader.toDouble(json['max_discount']);
    discount = JsonReader.toDouble(json['discount']);
    discountType = json['discount_type'];
    storeId = JsonReader.toInt(json['store_id']);
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['start_date'] = startDate;
    data['end_date'] = endDate;
    data['start_time'] = startTime;
    data['end_time'] = endTime;
    data['min_purchase'] = minPurchase;
    data['max_discount'] = maxDiscount;
    data['discount'] = discount;
    data['discount_type'] = discountType;
    data['store_id'] = storeId;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}

class Schedules {
  int? id;
  int? storeId;
  int? day;
  String? openingTime;
  String? closingTime;
  String? createdAt;
  String? updatedAt;

  Schedules(
      {this.id,
        this.storeId,
        this.day,
        this.openingTime,
        this.closingTime,
        this.createdAt,
        this.updatedAt});

  Schedules.fromJson(Map<String, dynamic> json) {
    id = JsonReader.toInt(json['id']);
    storeId = JsonReader.toInt(json['store_id']);
    day = JsonReader.toInt(json['day']);
    openingTime = json['opening_time'];
    closingTime = json['closing_time'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['store_id'] = storeId;
    data['day'] = day;
    data['opening_time'] = openingTime;
    data['closing_time'] = closingTime;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}

class Translations {
  int? id;
  String? translationableType;
  int? translationableId;
  String? locale;
  String? key;
  String? value;

  Translations(
      {this.id,
        this.translationableType,
        this.translationableId,
        this.locale,
        this.key,
        this.value,
      });

  Translations.fromJson(Map<String, dynamic> json) {
    id = JsonReader.toInt(json['id']);
    translationableType = json['translationable_type'];
    translationableId = JsonReader.toInt(json['translationable_id']);
    locale = json['locale'];
    key = json['key'];
    value = json['value'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['translationable_type'] = translationableType;
    data['translationable_id'] = translationableId;
    data['locale'] = locale;
    data['key'] = key;
    data['value'] = value;
    return data;
  }
}

class Storage {
  int? id;
  String? dataType;
  String? dataId;
  String? key;
  String? value;
  String? createdAt;
  String? updatedAt;

  Storage(
      {this.id,
        this.dataType,
        this.dataId,
        this.key,
        this.value,
        this.createdAt,
        this.updatedAt});

  Storage.fromJson(Map<String, dynamic> json) {
    id = JsonReader.toInt(json['id']);
    dataType = json['data_type'];
    dataId = json['data_id']?.toString();
    key = json['key'];
    value = json['value'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['data_type'] = dataType;
    data['data_id'] = dataId;
    data['key'] = key;
    data['value'] = value;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}

class Module {
  int? id;
  String? moduleName;
  String? moduleType;
  String? thumbnail;
  String? status;
  int? storesCount;
  String? createdAt;
  String? updatedAt;
  String? icon;
  int? themeId;
  String? description;
  int? allZoneService;
  String? iconFullUrl;
  String? thumbnailFullUrl;
  List<Null>? storage;
  List<Translations>? translations;

  Module(
      {this.id,
        this.moduleName,
        this.moduleType,
        this.thumbnail,
        this.status,
        this.storesCount,
        this.createdAt,
        this.updatedAt,
        this.icon,
        this.themeId,
        this.description,
        this.allZoneService,
        this.iconFullUrl,
        this.thumbnailFullUrl,
        this.storage,
        this.translations});

  Module.fromJson(Map<String, dynamic> json) {
    id = JsonReader.toInt(json['id']);
    moduleName = json['module_name'];
    moduleType = json['module_type'];
    thumbnail = json['thumbnail'];
    status = json['status']?.toString();
    storesCount = JsonReader.toInt(json['stores_count']);
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    icon = json['icon'];
    themeId = JsonReader.toInt(json['theme_id']);
    description = json['description'];
    allZoneService = JsonReader.toInt(json['all_zone_service']);
    iconFullUrl = json['icon_full_url'];
    thumbnailFullUrl = json['thumbnail_full_url'];
    if (json['translations'] != null) {
      translations = <Translations>[];
      json['translations'].forEach((v) {
        translations!.add(Translations.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['module_name'] = moduleName;
    data['module_type'] = moduleType;
    data['thumbnail'] = thumbnail;
    data['status'] = status;
    data['stores_count'] = storesCount;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['icon'] = icon;
    data['theme_id'] = themeId;
    data['description'] = description;
    data['all_zone_service'] = allZoneService;
    data['icon_full_url'] = iconFullUrl;
    data['thumbnail_full_url'] = thumbnailFullUrl;
    if (translations != null) {
      data['translations'] = translations!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}
