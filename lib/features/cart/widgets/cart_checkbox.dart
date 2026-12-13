import 'package:flutter/material.dart';
import 'package:sixam_mart/util/dimensions.dart';

class CartCheckbox extends StatelessWidget {
  final bool value;
  final VoidCallback onTap;
  const CartCheckbox({super.key, required this.value, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final Color primary = Theme.of(context).primaryColor;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
      child: Container(
        height: 20, width: 20,
        decoration: BoxDecoration(
          color: value ? primary : Colors.transparent,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: value ? primary : const Color(0xFFA3A3A3)),
        ),
        child: value ? const Icon(Icons.check, color: Colors.white, size: 14) : null,
      ),
    );
  }
}

// SUMMARY
// Small square checkbox used by the cart's monthly-order and extra-packaging rows, drawn to the Figma size with a grey outline
// that fills with the primary colour and a tick when ticked.
