import 'package:flutter/material.dart';

import 'status_pill.dart';
import 'tokens.dart';

/// A rounded track with a fill from the start edge (right in RTL).
class AppProgressBar extends StatelessWidget {
  const AppProgressBar({
    super.key,
    required this.value,
    this.color,
    this.height = AppSize.progressBar,
  });

  final double value;
  final Color? color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final v = value.isNaN ? 0.0 : value.clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(height / 2),
      child: Container(
        height: height,
        color: context.colors.line,
        alignment: AlignmentDirectional.centerStart,
        child: FractionallySizedBox(
          widthFactor: v,
          child: DecoratedBox(
            key: const Key('progressFill'),
            decoration: BoxDecoration(
              color: color ?? context.colors.accent,
              borderRadius: BorderRadius.circular(height / 2),
            ),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
  }
}

class ProgressSegment {
  const ProgressSegment(this.fraction, this.tone);

  final double fraction;
  final PillTone tone;
}

/// Segments drawn one after another from the start edge; the total is clamped
/// to the track.
class SegmentedProgressBar extends StatelessWidget {
  const SegmentedProgressBar({
    super.key,
    required this.segments,
    this.height = AppSize.progressBar,
  });

  final List<ProgressSegment> segments;
  final double height;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    var used = 0.0;
    for (var i = 0; i < segments.length; i++) {
      final raw = segments[i].fraction;
      final f = (raw.isNaN ? 0.0 : raw.clamp(0.0, 1.0)).toDouble();
      final take = f.clamp(0.0, 1.0 - used).toDouble();
      used += take;
      children.add(
        Flexible(
          flex: (take * 10000).round(),
          child: Container(
            key: Key('segment-$i'),
            color: pillColors(context.colors, segments[i].tone).$1,
          ),
        ),
      );
    }
    final rest = ((1.0 - used) * 10000).round();
    if (rest > 0) children.add(Spacer(flex: rest));
    return ClipRRect(
      borderRadius: BorderRadius.circular(height / 2),
      child: Container(
        height: height,
        color: context.colors.line,
        child: Row(children: children),
      ),
    );
  }
}
