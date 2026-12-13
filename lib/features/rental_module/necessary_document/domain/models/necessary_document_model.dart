import 'package:sixam_mart/api/json_reader.dart';
import 'package:sixam_mart/helper/type_converter_helper.dart';

class NecessaryDocumentModel {
  List<CustomerDocument> documents = [];
  DocumentRequirements? requirements;
  List<String> missing = [];
  bool ready = false;

  NecessaryDocumentModel.fromJson(Map<String, dynamic> json) {
    documents = ((json['documents'] as List?) ?? []).map((document) => CustomerDocument.fromJson(document)).toList();
    requirements = json['requirements'] != null ? DocumentRequirements.fromJson(json['requirements']) : null;
    missing = ((json['missing'] as List?) ?? []).map((item) => item.toString()).toList();
    // A server that does not say reads as nothing missing, so a booking is never held back on a guess.
    ready = json['ready'] ?? missing.isEmpty;
  }

  // An identity document is whichever type the customer chose, so it is the one that is not a licence.
  CustomerDocument? get drivingLicense => _inUse('driving_license');

  CustomerDocument? get identity => _inUse('identity');

  // Each type is kept on file apart, so an old one can sit beside the one the customer replaced it with. The one in use
  // is a valid one over an expired one, and then the one saved last.
  CustomerDocument? _inUse(String slot) {
    final List<CustomerDocument> candidates = documents.where((document) => document.slot == slot).toList();
    candidates.sort((a, b) {
      if(a.isExpired != b.isExpired) {
        return a.isExpired ? 1 : -1;
      }
      final DateTime? aSaved = DateTime.tryParse(a.updatedAt ?? '');
      final DateTime? bSaved = DateTime.tryParse(b.updatedAt ?? '');
      if(aSaved != null && bSaved != null && aSaved != bSaved) {
        return bSaved.compareTo(aSaved);
      }
      return (b.id ?? 0).compareTo(a.id ?? 0);
    });
    return candidates.firstOrNull;
  }

  // What stops a document from being booked with: one the platform still wants, or the one in use having run out.
  List<({String slot, bool expired})> get issues {
    final List<({String slot, bool expired})> issues = [];
    for(final CustomerDocument? document in [drivingLicense, identity]) {
      if(document != null && document.isExpired) {
        issues.add((slot: document.slot, expired: true));
      }
    }
    for(final String slot in missing.where((slot) => !issues.any((issue) => issue.slot == slot))) {
      issues.add((slot: slot, expired: false));
    }
    return issues;
  }

  bool get hasExpired => [drivingLicense, identity].any((document) => document?.isExpired ?? false);
}

class CustomerDocument {
  int? id;
  String? type;
  String? number;
  String? expiryDate;
  bool expired = false;
  List<DocumentFile> images = [];
  String? status;
  String? updatedAt;

  CustomerDocument.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    type = json['type'];
    number = json['number']?.toString();
    expiryDate = json['expiry_date']?.toString();
    expired = json['expired'] ?? false;
    images = ((json['images'] as List?) ?? []).map((image) => DocumentFile.fromJson(image)).toList();
    status = json['status'];
    updatedAt = json['updated_at']?.toString();
  }

  bool get isExpired => expired || status == 'expired';

  // The requirement this document answers; every identity type counts for the one identity slot.
  String get slot => type == 'driving_license' ? 'driving_license' : 'identity';
}

class DocumentFile {
  String? name;
  String? type;
  String? url;

  DocumentFile.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    type = json['type'];
    url = json['url'];
  }
}

class DocumentRequirements {
  bool drivingLicenseRequired = false;
  bool identityRequired = false;
  List<String> identityTypes = [];

  DocumentRequirements.fromJson(Map<String, dynamic> json) {
    drivingLicenseRequired = TypeConverterHelper.getBool(json['driving_license']);
    // Identity is on when its own status says so, and then only the types listed are on for the customer to pick.
    final dynamic identity = json['identity'];
    if(identity is Map) {
      identityRequired = TypeConverterHelper.getBool(identity['status']);
      identityTypes = JsonReader.toStringList(identity['types']) ?? [];
    }
  }
}

// SUMMARY
// The documents a customer has on file for driving a rental themselves, which one is in use for each requirement,
// whether it has expired, what the platform still requires of them, and whether between them they are enough to book.
