import 'package:flutter/material.dart';

class HeaderCircleButton extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;

  const HeaderCircleButton({super.key, required this.child, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).cardColor, shape: const CircleBorder(), elevation: 2,
      shadowColor: const Color(0x22000000),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: InkWell(customBorder: const CircleBorder(), onTap: onTap, child: child),
      ),
    );
  }
}

class HeaderSoftButton extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;

  const HeaderSoftButton({super.key, required this.child, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).disabledColor.withValues(alpha: 0.2),
      borderRadius: BorderRadius.circular(50),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: InkWell(borderRadius: BorderRadius.circular(50), onTap: onTap, child: child),
      ),
    );
  }
}

// SUMMARY
// Round icon-button shells for a collapsing page header: a raised card-coloured circle for use over a
// cover image, and a soft grey circle for the collapsed bar. Each wraps whatever icon it is given.
