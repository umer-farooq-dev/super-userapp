import 'package:file_picker/file_picker.dart';
import 'package:sixam_mart/common/models/response_model.dart';
import 'package:sixam_mart/features/rental_module/necessary_document/domain/models/necessary_document_model.dart';

abstract class NecessaryDocumentServiceInterface {
  Future<NecessaryDocumentModel?> getNecessaryDocument();
  Future<ResponseModel> saveDocument({
    required String type, required String number, required String expiryDate,
    required List<PlatformFile> images, required List<String> keepImages,
  });
}

// SUMMARY
// Contract for the documents a rental customer has on file, and for replacing one of them.
