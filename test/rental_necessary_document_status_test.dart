import 'package:flutter_test/flutter_test.dart';
import 'package:sixam_mart/features/rental_module/necessary_document/domain/models/necessary_document_model.dart';

Map<String, dynamic> document(String type, {String? status, bool expired = false, int id = 1, String? updatedAt}) {
  return <String, dynamic>{
    'id': id, 'type': type, 'number': 'N-$id', 'expiry_date': '2027-10-13', 'status': status, 'expired': expired, 'updated_at': updatedAt,
  };
}

NecessaryDocumentModel model({List<Map<String, dynamic>> documents = const [], List<String> missing = const [], bool? ready}) {
  return NecessaryDocumentModel.fromJson(<String, dynamic>{
    'documents': documents, 'missing': missing, 'ready': ?ready,
  });
}

void main() {
  test('a document has expired when the server says so either way, whatever state it is otherwise in', () {
    expect(CustomerDocument.fromJson(document('passport', status: 'approved', expired: true)).isExpired, isTrue);
    expect(CustomerDocument.fromJson(document('passport', status: 'expired')).isExpired, isTrue);
    expect(CustomerDocument.fromJson(document('driving_license', status: 'pending')).isExpired, isFalse);
    expect(CustomerDocument.fromJson(document('national_id', status: 'approved')).isExpired, isFalse);
  });

  test('every identity type answers the one identity requirement', () {
    expect(CustomerDocument.fromJson(document('driving_license')).slot, 'driving_license');
    expect(CustomerDocument.fromJson(document('passport')).slot, 'identity');
    expect(CustomerDocument.fromJson(document('national_id')).slot, 'identity');
  });

  test('the documents are flagged only when one in use has expired', () {
    expect(model(documents: [document('driving_license', status: 'pending'), document('passport', status: 'approved')]).hasExpired, isFalse);
    expect(model(documents: [document('driving_license', status: 'approved'), document('passport', status: 'expired', expired: true)]).hasExpired, isTrue);
    expect(model().hasExpired, isFalse);
  });

  test('what is missing and what has expired are listed once each', () {
    final NecessaryDocumentModel expiredLicense = model(
      documents: [document('driving_license', status: 'expired')], missing: ['driving_license', 'identity'],
    );
    expect(expiredLicense.issues, [(slot: 'driving_license', expired: true), (slot: 'identity', expired: false)]);
  });

  test('a server that does not say whether the documents are ready is read as nothing missing', () {
    expect(model(documents: [document('driving_license', status: 'pending')]).ready, isTrue);
    expect(model(documents: [document('driving_license', status: 'pending')], missing: ['identity']).ready, isFalse);
    expect(model(missing: ['identity'], ready: true).ready, isTrue);
  });

  test('a valid identity document is the one in use when an old expired one is still on file', () {
    final NecessaryDocumentModel replaced = model(documents: [
      document('national_id', status: 'expired', expired: true, id: 1),
      document('passport', status: 'pending', id: 2),
    ]);
    expect(replaced.identity!.type, 'passport');
    expect(replaced.issues, isEmpty);
    expect(replaced.hasExpired, isFalse);
  });

  test('the order the server lists documents in does not decide which one is in use', () {
    final List<Map<String, dynamic>> listed = [
      document('passport', status: 'pending', id: 2), document('national_id', status: 'expired', expired: true, id: 1),
    ];
    expect(model(documents: listed).identity!.type, 'passport');
    expect(model(documents: listed.reversed.toList()).identity!.type, 'passport');
  });

  test('of two valid documents of a kind, the one saved last is in use', () {
    final NecessaryDocumentModel saved = model(documents: [
      document('national_id', status: 'approved', id: 5, updatedAt: '2026-10-01 09:00:00'),
      document('passport', status: 'pending', id: 3, updatedAt: '2026-11-02 09:00:00'),
    ]);
    expect(saved.identity!.type, 'passport');
  });

  test('when every document of a kind has expired the newest is shown, and the kind is flagged', () {
    final NecessaryDocumentModel expiredAll = model(documents: [
      document('national_id', status: 'expired', expired: true, id: 1),
      document('passport', status: 'expired', expired: true, id: 2),
    ]);
    expect(expiredAll.identity!.type, 'passport');
    expect(expiredAll.issues, [(slot: 'identity', expired: true)]);
    expect(expiredAll.hasExpired, isTrue);
  });

  test('a licence and an identity are judged apart', () {
    final NecessaryDocumentModel mixed = model(documents: [
      document('driving_license', status: 'approved', id: 1),
      document('passport', status: 'expired', expired: true, id: 2),
    ]);
    expect(mixed.drivingLicense!.type, 'driving_license');
    expect(mixed.issues, [(slot: 'identity', expired: true)]);
  });

  test('one document of a kind is still the one in use, whatever state it is in', () {
    expect(model(documents: [document('driving_license', status: 'expired', expired: true)]).drivingLicense!.type, 'driving_license');
    expect(model().identity, isNull);
  });

  DocumentRequirements requirements(Map<String, dynamic> json) => DocumentRequirements.fromJson(json);

  test('identity is on, with its listed types, when its own status says so', () {
    final DocumentRequirements parsed = requirements({'driving_license': 1, 'identity': {'status': 1, 'types': ['national_id', 'passport']}});
    expect(parsed.drivingLicenseRequired, isTrue);
    expect(parsed.identityRequired, isTrue);
    expect(parsed.identityTypes, ['national_id', 'passport']);
  });

  test('only the types that are on are offered when just one is', () {
    expect(requirements({'identity': {'status': 1, 'types': ['passport']}}).identityTypes, ['passport']);
  });

  test('identity is off when its status is off, however the server writes the flag', () {
    expect(requirements({'identity': {'status': 0, 'types': ['passport']}}).identityRequired, isFalse);
    expect(requirements({'identity': {'status': '0', 'types': []}}).identityRequired, isFalse);
    expect(requirements({'driving_license': 1}).identityRequired, isFalse);
  });

  test('flags written as text still count as on', () {
    final DocumentRequirements parsed = requirements({'driving_license': '1', 'identity': {'status': '1', 'types': ['national_id']}});
    expect(parsed.drivingLicenseRequired, isTrue);
    expect(parsed.identityRequired, isTrue);
  });

  test('an identity block that is not a map reads as identity off, not a crash', () {
    expect(requirements({'identity': 1}).identityRequired, isFalse);
    expect(requirements({'identity': {'status': 1, 'types': 'passport'}}).identityTypes, isEmpty);
  });
}

// SUMMARY
// Checks how a customer's rental documents are judged: whether each has expired, whether the ones in use have,
// what is missing or expired, which document is in use when an old one sits beside its replacement, that an
// unanswered readiness never holds a booking back, and which identity types the requirements switch on.
