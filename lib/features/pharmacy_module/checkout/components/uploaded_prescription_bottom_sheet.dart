import 'package:image_picker/image_picker.dart';
import 'package:sixam_mart/features/pharmacy_module/checkout/pharmacy_checkout.dart';

class UploadedPrescriptionBottomSheet extends StatelessWidget {
  final List<XFile> files;
  final List<String> urls;
  const UploadedPrescriptionBottomSheet.files({super.key, required this.files}) : urls = const [];
  const UploadedPrescriptionBottomSheet.urls({super.key, required this.urls}) : files = const [];

  @override
  Widget build(BuildContext context) {
    final bool isUploaded = urls.isNotEmpty;
    return PharmacyFullScreenBottomSheet(
      bottomBar: CustomButton(buttonText: 'continue'.tr, onPressed: () => Get.back()),
      children: [
        Text('uploaded_prescription'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge)),
        const SizedBox(height: Dimensions.paddingSizeExtraSmall),
        Text(
          'view_your_uploaded_prescription_here'.tr,
          style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault, color: Theme.of(context).disabledColor),
        ),
        const SizedBox(height: Dimensions.paddingSizeLarge),

        PharmacySectionCard(children: [
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, crossAxisSpacing: Dimensions.paddingSizeDefault, mainAxisSpacing: Dimensions.paddingSizeDefault,
            ),
            itemCount: isUploaded ? urls.length : files.length,
            itemBuilder: (context, index) => InkWell(
              onTap: () => Get.to(
                () => isUploaded
                    ? PrescriptionImageViewer.urls(urls: urls, initialIndex: index)
                    : PrescriptionImageViewer.files(files: files, initialIndex: index),
                fullscreenDialog: true,
              ),
              borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
              child: isUploaded ? PrescriptionImageCard.url(url: urls[index]) : PrescriptionImageCard(file: files[index]),
            ),
          ),
        ]),
      ],
    );
  }
}

// SUMMARY
// Full-screen sheet listing a request's prescriptions in a two-column grid, read-only: the images picked on
// the phone before sending, or the ones already uploaded with a request. Tapping one opens it full screen,
// and Continue closes the sheet again.
