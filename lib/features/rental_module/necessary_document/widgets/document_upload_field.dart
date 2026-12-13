import 'dart:io';
import 'package:dotted_border/dotted_border.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_image.dart';
import 'package:sixam_mart/features/rental_module/necessary_document/controllers/necessary_document_controller.dart';
import 'package:sixam_mart/features/rental_module/necessary_document/domain/models/necessary_document_model.dart';
import 'package:sixam_mart/features/rental_module/necessary_document/widgets/document_upload_source_sheet.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class DocumentUploadField extends StatelessWidget {
  final String slot;
  final String title;
  final NecessaryDocumentController documentController;
  const DocumentUploadField({super.key, required this.slot, required this.title, required this.documentController});

  @override
  Widget build(BuildContext context) {
    final List<DocumentFile> kept = documentController.keptFiles(slot);
    final List<PlatformFile> picked = documentController.pickedFiles(slot);

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

      InkWell(
        onTap: () {
          if(documentController.canAddFile(slot)) {
            Get.bottomSheet(
              DocumentUploadSourceSheet(
                onFile: () => documentController.pickFile(slot),
                onPhoto: () => documentController.pickPhoto(slot),
              ),
              backgroundColor: Colors.transparent, isScrollControlled: true,
            );
          }
        },
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        child: DottedBorder(
          options: const RoundedRectDottedBorderOptions(
            color: Colors.blue,
            strokeWidth: 1,
            strokeCap: StrokeCap.round,
            dashPattern: [7, 6],
            padding: EdgeInsets.symmetric(vertical: Dimensions.paddingSizeExtraOverLarge),
            radius: Radius.circular(Dimensions.radiusDefault),
          ),
          child: SizedBox(
            width: double.infinity,
            child: Column(children: [
              const Icon(CupertinoIcons.cloud_upload, size: 40, color: Colors.blue),
              const SizedBox(height: Dimensions.paddingSizeDefault),

              RichText(text: TextSpan(children: [
                TextSpan(text: title, style: robotoMedium.copyWith(
                  fontSize: Dimensions.fontSizeLarge, color: Theme.of(context).textTheme.bodyLarge?.color,
                )),
                TextSpan(text: ' *', style: robotoMedium.copyWith(
                  fontSize: Dimensions.fontSizeLarge, color: Theme.of(context).colorScheme.error,
                )),
              ])),
              const SizedBox(height: Dimensions.paddingSizeExtraSmall),

              Text(
                '${'file_type'.tr}: ${NecessaryDocumentController.allowedExtensions.join(', ')}  •  ${'max_2_mb'.tr}',
                style: robotoRegular.copyWith(
                  fontSize: Dimensions.fontSizeDefault, color: Theme.of(context).disabledColor,
                ),
              ),
            ]),
          ),
        ),
      ),

      if(kept.isNotEmpty || picked.isNotEmpty) ...[
        const SizedBox(height: Dimensions.paddingSizeDefault),
        Wrap(spacing: Dimensions.paddingSizeSmall, runSpacing: Dimensions.paddingSizeSmall, children: [
          ...kept.map((file) => _Thumbnail(
            url: file.url, isPdf: file.type == 'pdf',
            onRemove: () => documentController.removeKeptFile(slot, file),
          )),
          ...picked.map((file) => _Thumbnail(
            path: file.path, isPdf: file.extension == 'pdf',
            onRemove: () => documentController.removePickedFile(slot, file),
          )),
        ]),
      ],
    ]);
  }
}

class _Thumbnail extends StatelessWidget {
  final String? url;
  final String? path;
  final bool isPdf;
  final VoidCallback onRemove;
  const _Thumbnail({this.url, this.path, required this.isPdf, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Stack(children: [

      ClipRRect(
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        child: SizedBox(
          height: 80, width: 100,
          child: isPdf
              ? Container(
                  color: Theme.of(context).disabledColor.withValues(alpha: 0.12),
                  child: Icon(Icons.picture_as_pdf_outlined, color: Theme.of(context).disabledColor),
                )
              : url != null ? CustomImage(image: url!, height: 80, width: 100)
              : Image.file(File(path!), height: 80, width: 100, fit: BoxFit.cover),
        ),
      ),

      PositionedDirectional(
        top: 4, end: 4,
        child: InkWell(
          onTap: onRemove,
          customBorder: const CircleBorder(),
          child: Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(color: Theme.of(context).cardColor, shape: BoxShape.circle),
            child: Icon(Icons.delete_outline, size: 14, color: Theme.of(context).colorScheme.error),
          ),
        ),
      ),
    ]);
  }
}

// SUMMARY
// The upload box on the edit-document screen: the dashed area that asks whether to add a file or a photo, and the
// files chosen so far, each removable before the document is saved.
