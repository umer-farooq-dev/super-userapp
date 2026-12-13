import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class SheetActionBar extends StatelessWidget {
  final bool canSave;
  final VoidCallback? onInstantService;
  final VoidCallback onCancel;
  final VoidCallback onSave;
  final EdgeInsets? padding;
  final String? saveLabel;

  const SheetActionBar({super.key,
    this.canSave = true, this.onInstantService,
    required this.onCancel, required this.onSave, this.padding, this.saveLabel,
  });

  @override
  Widget build(BuildContext context) {
    final bool isMultipleBooking = onInstantService != null;

    return Container(
      padding: padding ?? EdgeInsets.fromLTRB(
        Dimensions.paddingSizeDefault, Dimensions.paddingSizeDefault,
        Dimensions.paddingSizeDefault,
        MediaQuery.paddingOf(context).bottom + Dimensions.paddingSizeDefault,
      ),
      child: isMultipleBooking
          ? Row(children: [
              ElevatedButton(
                onPressed: onInstantService,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.surfaceBright,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: Dimensions.paddingSizeDefault,
                    vertical: Dimensions.paddingSizeDefault,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                  ),
                ),
                child: Text('instant_service'.tr,
                    style: robotoBold.copyWith(color: Theme.of(context).textTheme.bodyLarge?.color)),
              ),
              const Spacer(),
              TextButton(
                onPressed: onCancel,
                child: Text('cancel'.tr,
                    style: robotoBold.copyWith(color: Theme.of(context).textTheme.bodyLarge?.color)),
              ),
              const SizedBox(width: Dimensions.paddingSizeSmall),
              ElevatedButton(
                onPressed: canSave ? onSave : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  disabledBackgroundColor: Theme.of(context).primaryColor.withValues(alpha: 0.4),
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: Dimensions.paddingSizeLarge,
                    vertical: Dimensions.paddingSizeDefault,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                  ),
                ),
                child: Text('save'.tr, style: robotoBold.copyWith(color: Colors.white)),
              ),
            ])
          : Row(children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: onCancel,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.surfaceBright,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeDefault),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                    ),
                  ),
                  child: Text('cancel'.tr, style: robotoBold.copyWith(color: Theme.of(context).textTheme.bodyLarge?.color)),
                ),
              ),
              const SizedBox(width: Dimensions.paddingSizeDefault),
              Expanded(
                child: ElevatedButton(
                  onPressed: canSave ? onSave : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    disabledBackgroundColor: Theme.of(context).primaryColor.withValues(alpha: 0.4),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeDefault),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                    ),
                  ),
                  child: Text(saveLabel ?? 'save'.tr, style: robotoBold.copyWith(color: Colors.white)),
                ),
              ),
            ]),
    );
  }
}

// SUMMARY
// Cancel and save buttons at the foot of a picker sheet, with an optional instant service button. Used by the service
// date pickers and the pharmacy repeat schedule sheet.
