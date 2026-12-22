import 'package:flutter/material.dart';

import 'tokens.dart';

/// A thing to do at once from the [HomeHeader]: an icon in a circle over one or
/// two lines of [label]. The whole column answers to a tap; hover, press and
/// focus light the circle only, so the highlight is round like the action.
class QuickAction extends StatefulWidget {
  const QuickAction({super.key, required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  State<QuickAction> createState() => _QuickActionState();
}

class _QuickActionState extends State<QuickAction> {
  final _states = WidgetStatesController();

  @override
  void initState() {
    super.initState();
    _states.addListener(_changed);
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _states
      ..removeListener(_changed)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final lit = _states.value.any(
      (s) => s == WidgetState.hovered || s == WidgetState.pressed || s == WidgetState.focused,
    );
    return Semantics(
      button: true,
      child: InkWell(
        onTap: widget.onTap,
        statesController: _states,
        // The column draws nothing of its own: the circle shows the state.
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        splashFactory: NoSplash.splashFactory,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: AppSize.minTouch,
              height: AppSize.minTouch,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: lit ? p.onHeader.withValues(alpha: 0.12) : null,
                border: Border.all(color: p.headerLine),
              ),
              child: Icon(widget.icon, color: p.onHeader),
            ),
            const SizedBox(height: AppSpace.sm),
            Text(
              widget.label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: AppType.small.copyWith(color: p.onHeader),
            ),
          ],
        ),
      ),
    );
  }
}
