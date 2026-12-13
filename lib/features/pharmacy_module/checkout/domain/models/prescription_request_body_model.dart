class PrescriptionRequestBodyModel {
  final String orderType;
  final List<String> savedImages;
  final String? contactPersonName;
  final String? contactPersonNumber;
  final String? address;
  final String? latitude;
  final String? longitude;
  final String? addressType;
  final String? road;
  final String? house;
  final String? floor;
  final int? areaId;
  final int? zipCodeId;
  final String? deliveryInstruction;

  const PrescriptionRequestBodyModel({
    required this.orderType, required this.savedImages, this.contactPersonName, this.contactPersonNumber,
    this.address, this.latitude, this.longitude, this.addressType, this.road, this.house, this.floor,
    this.areaId, this.zipCodeId, this.deliveryInstruction,
  });

  Map<String, String> toJson() {
    final Map<String, String> data = <String, String>{'order_type': orderType};
    for (int index = 0; index < savedImages.length; index++) {
      // A multipart body cannot repeat a key, so the array goes out with indexed keys.
      data['saved_images[$index]'] = savedImages[index];
    }
    void putIfFilled(String key, Object? value) {
      final String text = value?.toString().trim() ?? '';
      if (text.isNotEmpty) {
        data[key] = text;
      }
    }
    putIfFilled('contact_person_name', contactPersonName);
    putIfFilled('contact_person_number', contactPersonNumber);
    putIfFilled('address', address);
    putIfFilled('latitude', latitude);
    putIfFilled('longitude', longitude);
    putIfFilled('address_type', addressType);
    putIfFilled('road', road);
    putIfFilled('house', house);
    putIfFilled('floor', floor);
    putIfFilled('area_id', areaId);
    putIfFilled('zip_code_id', zipCodeId);
    putIfFilled('delivery_instruction', deliveryInstruction);
    return data;
  }
}

// SUMMARY
// Body of a pharmacy prescription request: the order type, the saved-library images it reuses, and,
// for delivery, the contact, address, area or ZIP pick and delivery instruction. Empty fields are left out.
