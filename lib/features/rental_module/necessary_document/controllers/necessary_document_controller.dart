import 'package:flutter/widgets.dart';
import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sixam_mart/common/models/response_model.dart';
import 'package:sixam_mart/common/widgets/custom_snackbar.dart';
import 'package:sixam_mart/features/rental_module/necessary_document/domain/models/necessary_document_model.dart';
import 'package:sixam_mart/features/rental_module/necessary_document/domain/models/picked_photo.dart';
import 'package:sixam_mart/features/rental_module/necessary_document/domain/services/necessary_document_service_interface.dart';

class NecessaryDocumentController extends GetxController implements GetxService {
  final NecessaryDocumentServiceInterface necessaryDocumentServiceInterface;
  NecessaryDocumentController({required this.necessaryDocumentServiceInterface});

  static const int maxFiles = 4;
  static const int maxFileBytes = 2000000;
  static const List<String> allowedExtensions = ['jpg', 'jpeg', 'png', 'pdf'];

  NecessaryDocumentModel? _document;
  NecessaryDocumentModel? get document => _document;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isSaving = false;
  bool get isSaving => _isSaving;

  Future<void> getNecessaryDocument() async {
    _isLoading = true;
    // Screens ask for this from initState, which runs inside a build. Publishing the loading flag
    // there would mark a listening GetBuilder dirty while the framework is still building it.
    WidgetsBinding.instance.addPostFrameCallback((_) => update());

    _document = await necessaryDocumentServiceInterface.getNecessaryDocument();
    _isLoading = false;
    update();
  }

  // What the edit screen holds between opening and saving: the files already on file that are being
  // kept, and the ones just picked. The server deletes whatever is not named in the keep list.
  final Map<String, List<DocumentFile>> _keptFiles = {};
  final Map<String, List<PlatformFile>> _pickedFiles = {};

  List<DocumentFile> keptFiles(String slot) => _keptFiles[slot] ?? [];

  List<PlatformFile> pickedFiles(String slot) => _pickedFiles[slot] ?? [];

  int fileCount(String slot) => keptFiles(slot).length + pickedFiles(slot).length;

  void prepareEdit(String slot, CustomerDocument? document) {
    _keptFiles[slot] = List<DocumentFile>.from(document?.images ?? []);
    _pickedFiles[slot] = [];
  }

  bool canAddFile(String slot) {
    if(fileCount(slot) < maxFiles) {
      return true;
    }
    showCustomSnackBar('upload_1_to_4_files_for_the_document'.tr);
    return false;
  }

  Future<void> pickFile(String slot) async {
    await _addPicked(slot, await FilePicker.pickFile(type: FileType.custom, allowedExtensions: allowedExtensions));
  }

  Future<void> pickPhoto(String slot) async {
    // A phone photo is far over the size limit as it is, so it is brought down before it is weighed.
    final XFile? photo = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 80, maxWidth: 1920);
    if(photo != null) {
      await _addPicked(slot, PickedPhoto(photo, await photo.length()));
    }
  }

  Future<void> _addPicked(String slot, PlatformFile? file) async {
    if(file == null) {
      return;
    }
    // A gallery can hand back formats the document upload does not take, such as HEIC.
    if(!allowedExtensions.contains(file.extension?.toLowerCase())) {
      showCustomSnackBar('please_upload_a_jpg_png_or_pdf_file'.tr);
      return;
    }
    if((await file.length() ?? 0) > maxFileBytes) {
      showCustomSnackBar('please_upload_lower_size_file'.tr);
      return;
    }

    _pickedFiles[slot] = [...pickedFiles(slot), file];
    update();
  }

  void removeKeptFile(String slot, DocumentFile file) {
    _keptFiles[slot] = keptFiles(slot).where((kept) => kept.name != file.name).toList();
    update();
  }

  void removePickedFile(String slot, PlatformFile file) {
    // By the file itself, not its name: two photos can carry the same name, and one removal must not take both.
    _pickedFiles[slot] = pickedFiles(slot).where((picked) => !identical(picked, file)).toList();
    update();
  }

  Future<bool> saveDocument({
    required String slot, required String type, required String number, required String expiryDate,
  }) async {
    _isSaving = true;
    update();

    final ResponseModel response = await necessaryDocumentServiceInterface.saveDocument(
      type: type, number: number, expiryDate: expiryDate,
      images: pickedFiles(slot),
      keepImages: keptFiles(slot).map((file) => file.name ?? '').toList(),
    );
    _isSaving = false;
    if(!response.isSuccess) {
      showCustomSnackBar(response.message);
    }
    update();
    return response.isSuccess;
  }
}

// SUMMARY
// Holds the rental documents a customer has on file, and the files they are adding or removing
// while editing one, until it is uploaded. Files come from the file picker or the photo gallery.
