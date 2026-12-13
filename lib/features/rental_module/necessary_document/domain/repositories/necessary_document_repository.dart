import 'package:file_picker/file_picker.dart';
import 'package:get/get_connect/http/src/response/response.dart';
import 'package:sixam_mart/api/api_client.dart';
import 'package:sixam_mart/features/rental_module/necessary_document/domain/repositories/necessary_document_repository_interface.dart';
import 'package:sixam_mart/util/app_constants.dart';

class NecessaryDocumentRepository implements NecessaryDocumentRepositoryInterface {
  final ApiClient apiClient;
  NecessaryDocumentRepository({required this.apiClient});

  @override
  Future<Response> get(String? id) async {
    return await apiClient.getData(AppConstants.rentalDocumentUri, handleError: false);
  }

  @override
  Future<Response> save({
    required String type, required String number, required String expiryDate,
    required List<PlatformFile> images, required List<String> keepImages,
  }) async {
    final Map<String, String> body = {'type': type, 'number': number, 'expiry_date': expiryDate};
    // The files left out of this list are the ones the customer deleted, so the server drops them.
    for(int index = 0; index < keepImages.length; index++) {
      body['keep_images[$index]'] = keepImages[index];
    }

    return await apiClient.postMultipartData(
      AppConstants.rentalDocumentUri, body, [],
      multipartDoc: images.map((image) => MultipartDocument('images[]', image)).toList(),
      handleError: false,
    );
  }

  @override
  Future add(value) {
    throw UnimplementedError();
  }

  @override
  Future delete(int? id) {
    throw UnimplementedError();
  }

  @override
  Future getList({int? offset}) {
    throw UnimplementedError();
  }

  @override
  Future update(Map<String, dynamic> body, int? id) {
    throw UnimplementedError();
  }
}

// SUMMARY
// Reads the customer's rental documents and uploads a replacement for one of them.
