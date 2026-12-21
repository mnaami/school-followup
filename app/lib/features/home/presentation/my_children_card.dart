import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/ui/app_list_row.dart';
import '../../../core/ui/format_number.dart';
import '../../../core/ui/grouped_card.dart';
import '../../../core/ui/section_header.dart';
import '../../../core/ui/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../data/home_repository.dart';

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
        GroupedCard(
          children: [
            for (final c in children)
              AppListRow(
                key: Key('myChild-${c.studentId}'),
                avatarText: c.firstName,
                title: '${c.firstName} ${c.lastName}',
                subtitle: l.hizbOfTotal(formatHizb(c.hizbMemorized), c.hizbTotal),
                chevron: true,
                onTap: () => context.push('/children/${c.studentId}'),
              ),
          ],
        ),
      ],
    );
  }
}

/// The «أبنائي» card on a staff home (teacher or admin), fed by the parent
/// home; nothing while it first loads or fails. A refresh keeps the children
/// on screen. A user change is a reload, not a refresh (the parent home
/// watches the user), so a previous user's children never show.
class ChildrenCardSlot extends ConsumerWidget {
  const ChildrenCardSlot({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref
        .watch(parentHomeProvider)
        .when(
          skipLoadingOnRefresh: true,
          loading: () => const SizedBox.shrink(),
          error: (_, _) => const SizedBox.shrink(),
          data: (home) => home.children.isEmpty
              ? const SizedBox.shrink()
              : Padding(
                  padding: const EdgeInsets.only(top: AppSpace.xl),
                  child: MyChildrenCard(children: home.children.toList()),
                ),
        );
  }
}
