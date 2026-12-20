import 'package:flutter/material.dart';

import 'tokens.dart';

/// The first letter of [name] on a soft teal circle.
class InitialAvatar extends StatelessWidget {
  const InitialAvatar(this.name, {super.key, this.size = AppSize.avatar});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final trimmed = name.trim();
    final letter = trimmed.isEmpty ? '' : String.fromCharCodes(trimmed.runes.take(1));
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: AppColors.primarySoft,
          shape: BoxShape.circle,
        ),
        child: Text(
          letter,
          style: AppType.titleMedium.copyWith(color: AppColors.onPrimarySoft),
        ),
      ),
    );
  }
}
