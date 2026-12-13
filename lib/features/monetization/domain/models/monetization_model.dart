class BoostPackageModel {
  final int id;
  final String name;
  final int durationHours;
  final double priceXof;
  final int priorityWeight;

  const BoostPackageModel({
    required this.id,
    required this.name,
    required this.durationHours,
    required this.priceXof,
    this.priorityWeight = 1,
  });

  factory BoostPackageModel.fromJson(Map<String, dynamic> json) {
    return BoostPackageModel(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      name: json['name']?.toString() ?? '',
      durationHours: int.tryParse(json['duration_hours']?.toString() ?? '') ?? 24,
      priceXof: double.tryParse(json['price_xof']?.toString() ?? '') ?? 0,
      priorityWeight: int.tryParse(json['priority_weight']?.toString() ?? '') ?? 1,
    );
  }
}

class SponsoredVideoAdModel {
  final int id;
  final String title;
  final String videoUrl;
  final String? targetCity;
  final String? targetLanguage;
  final double budgetXof;

  const SponsoredVideoAdModel({
    required this.id,
    required this.title,
    required this.videoUrl,
    this.targetCity,
    this.targetLanguage,
    this.budgetXof = 0,
  });

  factory SponsoredVideoAdModel.fromJson(Map<String, dynamic> json) {
    return SponsoredVideoAdModel(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      title: json['title']?.toString() ?? '',
      videoUrl: json['video_url']?.toString() ?? '',
      targetCity: json['target_city']?.toString(),
      targetLanguage: json['target_language']?.toString(),
      budgetXof: double.tryParse(json['budget_xof']?.toString() ?? '') ?? 0,
    );
  }
}

class SellerKycModel {
  final int id;
  final String? businessName;
  final String documentType;
  final String documentNumber;
  final String status;
  final String? adminNote;

  const SellerKycModel({
    required this.id,
    this.businessName,
    required this.documentType,
    required this.documentNumber,
    required this.status,
    this.adminNote,
  });

  bool get isVerified => status == 'approved';

  factory SellerKycModel.fromJson(Map<String, dynamic> json) {
    return SellerKycModel(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      businessName: json['business_name']?.toString(),
      documentType: json['document_type']?.toString() ?? 'cnib',
      documentNumber: json['document_number']?.toString() ?? '',
      status: json['status']?.toString() ?? 'pending',
      adminNote: json['admin_note']?.toString(),
    );
  }
}
