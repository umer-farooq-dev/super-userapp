import 'package:sixam_mart/features/store/domain/models/store_model.dart';

class VendorStoresModel {
  VendorProfile? vendor;
  List<Store>? stores;

  VendorStoresModel({this.vendor, this.stores});

  VendorStoresModel.fromJson(Map<String, dynamic> json) {
    vendor = json['vendor'] is Map<String, dynamic> ? VendorProfile.fromJson(json['vendor']) : null;
    if(json['stores'] is List) {
      stores = (json['stores'] as List).map((dynamic store) => Store.fromJson(store)).toList();
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['vendor'] = vendor?.toJson();
    data['stores'] = stores?.map((Store store) => store.toJson()).toList();
    return data;
  }
}

class VendorProfile {
  int? id;
  String? name;
  String? phone;
  String? email;
  String? address;
  String? imageFullUrl;

  VendorProfile({this.id, this.name, this.phone, this.email, this.address, this.imageFullUrl});

  VendorProfile.fromJson(Map<String, dynamic> json) {
    id = int.tryParse('${json['id']}');
    name = json['name']?.toString();
    phone = json['phone']?.toString();
    email = json['email']?.toString();
    address = json['address']?.toString();
    imageFullUrl = json['image_full_url']?.toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['phone'] = phone;
    data['email'] = email;
    data['address'] = address;
    data['image_full_url'] = imageFullUrl;
    return data;
  }
}

// SUMMARY
// Response of the vendor-stores endpoint: the vendor's public profile (name, phone, email,
// address, avatar) and the vendor's stores in the current module.
