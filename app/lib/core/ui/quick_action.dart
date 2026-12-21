import 'package:flutter/material.dart';

import 'tokens.dart';

/// A thing to do at once from the [HomeHeader]: an icon in a circle over one or
/// two lines of [label]. The whole column answers to a tap.
class QuickAction extends StatelessWidget {
  const QuickAction({super.key, required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.cardAll,
        overlayColor: WidgetStatePropertyAll(p.onHeader.withValues(alpha: 0.12)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: AppSize.minTouch,
              height: AppSize.minTouch,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: p.headerLine),
              ),
              child: Icon(icon, color: p.onHeader),
            ),
            const SizedBox(height: AppSpace.sm),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: AppType.bodySmall.copyWith(color: p.onHeader),
            ),
          ],
        ),
      ),
    );
  }
}
