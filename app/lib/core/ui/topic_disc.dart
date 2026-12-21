import 'package:flutter/material.dart';

import 'tokens.dart';

/// What a row is about. It decides the color of its disc, so that screens
/// never pick one.
enum Topic { revision, attendance, classes, parents, reports, language, prayerTimes, neutral }

/// The icon at the start of a row, on the color of its [topic]. Decoration: the
/// row's title says the same to screen readers.
class TopicDisc extends StatelessWidget {
  const TopicDisc(this.topic, this.icon, {super.key});

  final Topic topic;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final ground = switch (topic) {
      Topic.revision || Topic.prayerTimes => p.catGold,
      Topic.attendance || Topic.language => p.catGreen,
      Topic.classes => p.catSky,
      Topic.parents => p.catRose,
      Topic.reports => p.catViolet,
      Topic.neutral => p.accentSoft,
    };
    return ExcludeSemantics(
      child: Container(
        width: AppSize.avatar,
        height: AppSize.avatar,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: ground, shape: BoxShape.circle),
        child: Icon(icon, size: AppSize.iconDisc, color: topic == Topic.neutral ? p.onAccentSoft : p.onCat),
      ),
    );
  }
}
