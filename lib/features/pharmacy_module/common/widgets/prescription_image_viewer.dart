import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class PrescriptionImageViewer extends StatefulWidget {
  final List<ImageProvider> images;
  final List<String> titles;
  final int initialIndex;

  PrescriptionImageViewer.files({super.key, required List<XFile> files, required this.initialIndex})
      : images = files.map<ImageProvider>((XFile file) => GetPlatform.isWeb ? NetworkImage(file.path) : FileImage(File(file.path))).toList(),
        titles = files.map((XFile file) => file.name).toList();

  PrescriptionImageViewer.urls({super.key, required List<String> urls, required this.initialIndex})
      : images = urls.map<ImageProvider>((String url) => NetworkImage(url)).toList(),
        titles = urls.map((String url) => Uri.parse(url).pathSegments.lastOrNull ?? '').toList();

  @override
  State<PrescriptionImageViewer> createState() => _PrescriptionImageViewerState();
}

class _PrescriptionImageViewerState extends State<PrescriptionImageViewer> {
  late final PageController _pageController = PageController(initialPage: widget.initialIndex);
  late int _currentIndex = widget.initialIndex;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    _pageController.animateToPage(index, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
            child: Row(children: [
              Expanded(child: Text(
                widget.titles[_currentIndex], maxLines: 1, overflow: TextOverflow.ellipsis,
                style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge, color: Colors.white),
              )),
              const SizedBox(width: Dimensions.paddingSizeSmall),
              _CircleIconButton(icon: Icons.close, onTap: () => Get.back()),
            ]),
          ),

          Expanded(child: Stack(alignment: Alignment.center, children: [
            PhotoViewGallery.builder(
              pageController: _pageController,
              itemCount: widget.images.length,
              backgroundDecoration: const BoxDecoration(color: Colors.black),
              onPageChanged: (int index) => setState(() => _currentIndex = index),
              builder: (context, index) => PhotoViewGalleryPageOptions(
                imageProvider: widget.images[index],
                minScale: PhotoViewComputedScale.contained * 0.7,
                maxScale: PhotoViewComputedScale.contained *0.9,
              ),
            ),

            if(_currentIndex > 0)
              Positioned(
                left: Dimensions.paddingSizeSmall,
                child: _CircleIconButton(icon: Icons.arrow_back, onTap: () => _goTo(_currentIndex - 1)),
              ),
            if(_currentIndex < widget.images.length - 1)
              Positioned(
                right: Dimensions.paddingSizeSmall,
                child: _CircleIconButton(icon: Icons.arrow_forward, onTap: () => _goTo(_currentIndex + 1)),
              ),
          ])),
        ]),
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _CircleIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        height: 40, width: 40,
        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
        child: Icon(icon, size: 20, color: Colors.black87),
      ),
    );
  }
}

// SUMMARY
// Full-screen black viewer for prescription images, picked files or server URLs. Shows the current file's name
// with a close button, lets the customer swipe, pinch-zoom and step through the images with
// the side arrows, and starts on the image that was tapped.
