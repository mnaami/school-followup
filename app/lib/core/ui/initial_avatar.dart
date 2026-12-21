import 'package:flutter/material.dart';

import 'tokens.dart';

/// The first letter of [name] on the avatar disc.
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
        decoration: BoxDecoration(
          color: context.colors.avatar,
          shape: BoxShape.circle,
        ),
        child: Text(
          letter,
          style: AppType.rowTitleStrong.copyWith(
            color: context.colors.onAvatar,
          ),
        ),
      ),
    );
  }
}

/// «حلقة» and «ال», written as code points: no interface text in Dart.
const _classWord = '\u062D\u0644\u0642\u0629';
const _article = '\u0627\u0644';

/// The letter on a class's disc: that of its own name, so that «حلقة عمر»,
/// «حلقة البراعم» and «حلقة خالد» show ع، ب، خ. A leading «حلقة» is skipped,
/// then «ال» when at least two letters stay; else the name's first letter.
String classInitial(String name) {
  String first(String s) => s.isEmpty ? '' : String.fromCharCodes(s.runes.take(1));
  final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
  if (words.isEmpty) return '';
  var word = words.first == _classWord && words.length > 1 ? words[1] : words.first;
  if (word.startsWith(_article) && word.runes.length - 2 >= 2) word = word.substring(2);
  return first(word);
}
