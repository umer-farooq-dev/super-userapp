import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:sixam_mart/features/rental_module/necessary_document/domain/models/necessary_document_model.dart';
import 'package:sixam_mart/util/app_constants.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class DocumentImagePreviewBottomSheet extends StatefulWidget {
  final List<DocumentFile> images;
  final int initialIndex;
  const DocumentImagePreviewBottomSheet({super.key, required this.images, required this.initialIndex});

  @override
  State<DocumentImagePreviewBottomSheet> createState() => _DocumentImagePreviewBottomSheetState();
}

class _DocumentImagePreviewBottomSheetState extends State<DocumentImagePreviewBottomSheet> {
  late final PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final DocumentFile currentImage = widget.images[_currentIndex];

    return SizedBox(
      height: MediaQuery.sizeOf(context).height,
      child: SafeArea(child: Column(children: [

        Padding(
          padding: const EdgeInsets.fromLTRB(
            Dimensions.paddingSizeDefault, Dimensions.paddingSizeSmall, Dimensions.paddingSizeSmall, Dimensions.paddingSizeSmall,
          ),
          child: Row(children: [
            Expanded(child: Text(
              currentImage.name ?? currentImage.url?.split('/').last ?? '',
              maxLines: 1, overflow: TextOverflow.ellipsis,
              style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge, color: Colors.white),
            )),

            if(widget.images.length > 1)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
                child: Text(
                  '${_currentIndex + 1}/${widget.images.length}',
                  style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault, color: Colors.white70),
                ),
              ),

            InkWell(
              onTap: () => Get.back(),
              customBorder: const CircleBorder(),
              child: Container(
                padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: const Icon(Icons.close, color: Colors.black, size: 20),
              ),
            ),
          ]),
        ),

        Expanded(child: Stack(alignment: Alignment.center, children: [
          PhotoViewGallery.builder(
            scrollPhysics: const BouncingScrollPhysics(),
            backgroundDecoration: const BoxDecoration(color: Colors.transparent),
            itemCount: widget.images.length,
            pageController: _pageController,
            builder: (context, index) {
              final String url = widget.images[index].url ?? '';
              return PhotoViewGalleryPageOptions(
                imageProvider: kIsWeb ? NetworkImage('${AppConstants.baseUrl}/image-proxy?url=$url') : NetworkImage(url),
                initialScale: PhotoViewComputedScale.contained,
                minScale: PhotoViewComputedScale.contained,
                maxScale: PhotoViewComputedScale.covered * 3,
                errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image_outlined, color: Colors.white54, size: 48),
              );
            },
            loadingBuilder: (context, event) => const Center(child: CircularProgressIndicator(color: Colors.white)),
            onPageChanged: (index) => setState(() => _currentIndex = index),
          ),

          if(_currentIndex > 0)
            Positioned(
              left: Dimensions.paddingSizeSmall,
              child: _navigationButton(Icons.chevron_left, () => _pageController.previousPage(
                duration: const Duration(milliseconds: 300), curve: Curves.easeInOut,
              )),
            ),

          if(_currentIndex < widget.images.length - 1)
            Positioned(
              right: Dimensions.paddingSizeSmall,
              child: _navigationButton(Icons.chevron_right, () => _pageController.nextPage(
                duration: const Duration(milliseconds: 300), curve: Curves.easeInOut,
              )),
            ),
        ])),
      ])),
    );
  }

  Widget _navigationButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 6)],
        ),
        child: Icon(icon, color: Colors.black87, size: 24),
      ),
    );
  }
}

// SUMMARY
// Full-screen bottom sheet that previews a document's uploaded photographs. Shows the file name and
// position, lets the customer swipe or tap arrows between images, pinch to zoom, and close the sheet.
