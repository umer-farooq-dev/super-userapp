class ClassifiedAttributeModel {
  final int id;
  final String name;
  final String fieldKey;
  final String fieldType;
  final List<String> options;
  final bool isRequired;

  const ClassifiedAttributeModel({
    required this.id,
    required this.name,
    required this.fieldKey,
    required this.fieldType,
    this.options = const [],
    this.isRequired = false,
  });

  factory ClassifiedAttributeModel.fromJson(Map<String, dynamic> json) {
    final dynamic rawOpts = json['options_json'];
    return ClassifiedAttributeModel(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      name: json['name']?.toString() ?? '',
      fieldKey: json['field_key']?.toString() ?? '',
      fieldType: json['field_type']?.toString() ?? 'text',
      options: rawOpts is List ? rawOpts.map((e) => e.toString()).toList() : const [],
      isRequired: json['is_required'] == true || json['is_required'] == 1,
    );
  }
}

class ClassifiedCategoryModel {
  final int id;
  final String name;
  final String slug;
  final String verticalType;
  final String? iconFullUrl;
  final String? voicePromptKey;
  final List<ClassifiedAttributeModel> attributes;

  const ClassifiedCategoryModel({
    required this.id,
    required this.name,
    required this.slug,
    required this.verticalType,
    this.iconFullUrl,
    this.voicePromptKey,
    this.attributes = const [],
  });

  factory ClassifiedCategoryModel.fromJson(Map<String, dynamic> json) {
    final dynamic rawAttrs = json['attributes'];
    return ClassifiedCategoryModel(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      name: json['name']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      verticalType: json['vertical_type']?.toString() ?? 'classifieds',
      iconFullUrl: json['icon_full_url']?.toString(),
      voicePromptKey: json['voice_prompt_key']?.toString(),
      attributes: rawAttrs is List
          ? rawAttrs
              .whereType<Map<String, dynamic>>()
              .map(ClassifiedAttributeModel.fromJson)
              .toList()
          : const [],
    );
  }
}

class ClassifiedListingModel {
  final int id;
  final int userId;
  final int categoryId;
  final String? categoryName;
  final String title;
  final String? description;
  final double price;
  final bool isNegotiable;
  final String condition;
  final String? voiceNoteFullUrl;
  final String? videoFullUrl;
  final List<String> imagesFullUrl;
  final Map<String, dynamic> attributesJson;
  final String? addressText;
  final String approvalStatus;
  final String status;
  final bool isBoosted;
  final int viewsCount;
  final String? sellerName;
  final String? sellerPhone;

  const ClassifiedListingModel({
    required this.id,
    required this.userId,
    required this.categoryId,
    this.categoryName,
    required this.title,
    this.description,
    required this.price,
    this.isNegotiable = true,
    this.condition = 'used',
    this.voiceNoteFullUrl,
    this.videoFullUrl,
    this.imagesFullUrl = const [],
    this.attributesJson = const {},
    this.addressText,
    this.approvalStatus = 'pending',
    this.status = 'active',
    this.isBoosted = false,
    this.viewsCount = 0,
    this.sellerName,
    this.sellerPhone,
  });

  factory ClassifiedListingModel.fromJson(Map<String, dynamic> json) {
    final dynamic rawImgs = json['images_full_url'];
    final dynamic rawAttrs = json['attributes_json'];
    final dynamic cat = json['category'];
    final dynamic user = json['user'];

    return ClassifiedListingModel(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      userId: int.tryParse(json['user_id']?.toString() ?? '') ?? 0,
      categoryId: int.tryParse(json['classified_category_id']?.toString() ?? '') ?? 0,
      categoryName: cat is Map ? cat['name']?.toString() : null,
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString(),
      price: double.tryParse(json['price']?.toString() ?? '') ?? 0,
      isNegotiable: json['is_negotiable'] == true || json['is_negotiable'] == 1,
      condition: json['condition']?.toString() ?? 'used',
      voiceNoteFullUrl: json['voice_note_full_url']?.toString(),
      videoFullUrl: json['video_full_url']?.toString(),
      imagesFullUrl: rawImgs is List ? rawImgs.map((e) => e.toString()).toList() : const [],
      attributesJson: rawAttrs is Map ? Map<String, dynamic>.from(rawAttrs) : const {},
      addressText: json['address_text']?.toString(),
      approvalStatus: json['approval_status']?.toString() ?? 'pending',
      status: json['status']?.toString() ?? 'active',
      isBoosted: json['is_boosted'] == true || json['is_boosted'] == 1,
      viewsCount: int.tryParse(json['views_count']?.toString() ?? '') ?? 0,
      sellerName: user is Map ? '${user['f_name'] ?? ''} ${user['l_name'] ?? ''}'.trim() : null,
      sellerPhone: user is Map ? user['phone']?.toString() : null,
    );
  }
}
