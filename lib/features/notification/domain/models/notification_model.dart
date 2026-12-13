class NotificationModel {
  int? id;
  Data? data;
  String? createdAt;
  String? updatedAt;
  String? imageFullUrl;

  NotificationModel({this.id, this.data, this.createdAt, this.updatedAt, this.imageFullUrl});

  NotificationModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    imageFullUrl = json['image_full_url'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['image_full_url'] = imageFullUrl;
    return data;
  }
}

class Data {
  String? title;
  String? description;
  String? imageFullUrl;
  String? type;
  int? orderId;
  int? itemId;
  int? storeId;
  int? moduleId;

  Data({this.title, this.description, this.imageFullUrl, this.type, this.orderId, this.itemId, this.storeId, this.moduleId});

  Data.fromJson(Map<String, dynamic> json) {
    title = json['title'];
    description = json['description'].toString();
    imageFullUrl = json['image_full_url'];
    type = json['type'];
    orderId = int.tryParse('${json['order_id']}');
    itemId = int.tryParse('${json['item_id']}');
    storeId = int.tryParse('${json['store_id']}');
    moduleId = int.tryParse('${json['module_id']}');
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['title'] = title;
    data['description'] = description;
    data['image_full_url'] = imageFullUrl;
    data['type'] = type;
    data['order_id'] = orderId;
    data['item_id'] = itemId;
    data['store_id'] = storeId;
    data['module_id'] = moduleId;
    return data;
  }
}

// SUMMARY
// A row of the customer notification list: id, timestamps, image and its data block holding the title,
// description, type and the order, booking, medicine, store and module ids the notification is about.
