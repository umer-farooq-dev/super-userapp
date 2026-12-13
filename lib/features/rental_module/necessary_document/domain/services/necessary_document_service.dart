import 'package:file_picker/file_picker.dart';
import 'package:get/get_connect/http/src/response/response.dart';
import 'package:sixam_mart/api/api_client.dart';
import 'package:sixam_mart/api/response_parser.dart';
import 'package:sixam_mart/common/models/response_model.dart';
import 'package:sixam_mart/features/rental_module/necessary_document/domain/models/necessary_document_model.dart';
import 'package:sixam_mart/features/rental_module/necessary_document/domain/repositories/necessary_document_repository_interface.dart';
import 'package:sixam_mart/features/rental_module/necessary_document/domain/services/necessary_document_service_interface.dart';

class NecessaryDocumentService implements NecessaryDocumentServiceInterface {
  final NecessaryDocumentRepositoryInterface necessaryDocumentRepositoryInterface;
  NecessaryDocumentService({required this.necessaryDocumentRepositoryInterface});

  @override
  Future<NecessaryDocumentModel?> getNecessaryDocument() async {
    final Response response = await necessaryDocumentRepositoryInterface.get(null);
    if(!ApiClient.isSuccessCode(response.statusCode)) {
      return null;
    }
    final Map<String, dynamic>? document = ResponseParser.objectOf(response.body);
    return document == null ? null : NecessaryDocumentModel.fromJson(document);
  }

  @override
  Future<ResponseModel> saveDocument({
    required String type, required String number, required String expiryDate,
    required List<PlatformFile> images, required List<String> keepImages,
  }) async {
    final Response response = await necessaryDocumentRepositoryInterface.save(
      type: type, number: number, expiryDate: expiryDate, images: images, keepImages: keepImages,
    );
    return ResponseModel(
      ApiClient.isSuccessCode(response.statusCode),
      ApiClient.envelopeErrorMessageOf(response.body) ?? response.statusText ?? '',
    );
  }
}

// SUMMARY
// Turns the documents endpoint's answer into the model the screens render, and reports whether a
// document the customer uploaded was accepted.
