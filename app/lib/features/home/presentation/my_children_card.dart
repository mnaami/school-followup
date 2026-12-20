import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/ui/app_list_row.dart';
import '../../../core/ui/format_number.dart';
import '../../../core/ui/section_header.dart';
import '../../../core/ui/tokens.dart';
import '../../../l10n/app_localizations.dart';
import 'home_layout.dart';

/// «أبنائي» on the staff home of a user who is also a parent: one compact
/// row per child.
class MyChildrenCard extends StatelessWidget {
  const MyChildrenCard({super.key, required this.children});

  final List<ChildCardDto> children;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: l.childrenTitle,
          actionLabel: l.seeAll,
          actionKey: const Key('myChildrenSeeAll'),
          onAction: () => context.push('/children'),
        ),
        for (final c in children) ...[
          homeRowGap,
          AppListRow(
            key: Key('myChild-${c.studentId}'),
            avatarText: c.firstName,
            title: '${c.firstName} ${c.lastName}',
            subtitle: l.hizbOfTotal(formatHizb(c.hizbMemorized), c.hizbTotal),
            onTap: () => context.push('/children/${c.studentId}'),
          ),
        ],
        const SizedBox(height: AppSpace.xs),
      ],
    );
  }
}
