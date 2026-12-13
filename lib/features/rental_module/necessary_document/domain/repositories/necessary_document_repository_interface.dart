import 'package:file_picker/file_picker.dart';
import 'package:sixam_mart/interfaces/repository_interface.dart';

abstract class NecessaryDocumentRepositoryInterface extends RepositoryInterface {
  Future<dynamic> save({
    required String type, required String number, required String expiryDate,
    required List<PlatformFile> images, required List<String> keepImages,
  });
}

// SUMMARY
// Contract for reading and saving the rental documents a customer has on file.
