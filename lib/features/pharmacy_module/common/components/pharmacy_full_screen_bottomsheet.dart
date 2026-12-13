import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sixam_mart/common/widgets/custom_image.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class PharmacyFullScreenBottomSheet extends StatelessWidget {
  final String? title;
  final List<Widget> children;
  final Widget bottomBar;
  const PharmacyFullScreenBottomSheet({super.key, this.title, required this.children, required this.bottomBar});

  static Future<void> show(BuildContext context, Widget sheet, {bool isRounded = false}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(isRounded ? Dimensions.radiusDefault : 0)),
      ),
      builder: (sheetContext) => SizedBox(
        height: MediaQuery.sizeOf(context).height,
        // A modal sheet does not make room for the keyboard itself, so a focused field would sit under it.
        child: Padding(padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheetContext).bottom), child: sheet),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(children: [
        const SizedBox(height: Dimensions.paddingSizeExtraLarge + Dimensions.paddingSizeSmall),
        Padding(
          padding: const EdgeInsets.fromLTRB(Dimensions.paddingSizeLarge, Dimensions.paddingSizeDefault, Dimensions.paddingSizeDefault, Dimensions.paddingSizeDefault),
          child: Row(children: [
            Expanded(child: Text(title ?? '', style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge))),
            InkWell(
              customBorder: const CircleBorder(),
              onTap: () => Get.back(),
              child: Container(
                height: 36, width: 36,
                decoration: BoxDecoration(color: Theme.of(context).disabledColor.withValues(alpha: 0.1), shape: BoxShape.circle),
                child: Icon(Icons.close, size: 18, color: Theme.of(context).textTheme.bodyLarge?.color),
              ),
            ),
          ]),
        ),
        Divider(height: 1, color: Theme.of(context).disabledColor.withValues(alpha: 0.6)),

        Expanded(child: SingleChildScrollView(
          padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
        )),

        Divider(height: 1, color: Theme.of(context).disabledColor.withValues(alpha: 0.2)),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
            child: bottomBar,
          ),
        ),
      ]),
    );
  }
}

class PharmacySectionCard extends StatelessWidget {
  final List<Widget> children;
  const PharmacySectionCard({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge),
        border: Border.all(color: Theme.of(context).disabledColor.withValues(alpha: 0.2)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }
}

class PrescriptionImageCard extends StatelessWidget {
  final XFile? file;
  final String? url;
  const PrescriptionImageCard({super.key, required XFile this.file}) : url = null;
  const PrescriptionImageCard.url({super.key, required String this.url}) : file = null;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
        border: Border.all(color: Theme.of(context).disabledColor.withValues(alpha: 0.2), width: 2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Dimensions.radiusLarge - 2),
        child: url != null
            ? CustomImage(image: url!, fit: BoxFit.cover, width: double.infinity, height: double.infinity)
            : GetPlatform.isWeb ? Image.network(file!.path, fit: BoxFit.cover) : Image.file(File(file!.path), fit: BoxFit.cover),
      ),
    );
  }
}

// SUMMARY
// Shared building blocks for the pharmacy's full-screen sheets: the edge-to-edge sheet itself
// with its optional title, close button, scrolling body that shrinks above the keyboard and bottom bar, the bordered section card,
// and the rounded, bordered card that previews one prescription image, picked on the phone or already uploaded.
