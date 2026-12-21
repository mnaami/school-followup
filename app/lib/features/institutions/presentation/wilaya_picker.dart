import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';

import '../../../core/ui/tokens.dart';
import '../../../l10n/app_localizations.dart';

/// The wilaya's name: Arabic in Arabic, Latin in any other language.
String wilayaName(BuildContext context, WilayaDto w) =>
    Localizations.localeOf(context).languageCode == 'ar' ? w.nameAr : w.nameLatin;

/// Other spellings people type, by wilaya code: the French name of 16, and
/// the names 11 (Tamanghasset) and 53 (Ain Salah) go by in Arabic.
const _aliases = {
  '16': ['Alger'],
  '11': ['\u062A\u0627\u0645\u0646\u063A\u0633\u062A'],
  '53': ['\u0639\u064A\u0646 \u0635\u0627\u0644\u062D'],
};

/// Whether [query] is part of the wilaya's Arabic name, Latin name, code or
/// alias, whatever the case, the accents, the apostrophes and the forms of alef.
bool wilayaMatches(WilayaDto w, String query) {
  final q = _fold(query);
  return [w.nameAr, w.nameLatin, w.code, ...?_aliases[w.code]].any((s) => _fold(s).contains(q));
}

// Escapes: Arabic text lives in the ARBs only (arb_parity_test).
const _folds = {
  'à': 'a', 'â': 'a', 'é': 'e', 'è': 'e', 'ê': 'e', 'ï': 'i', 'î': 'i', 'ô': 'o', 'û': 'u', //
  '\u0622': '\u0627', '\u0623': '\u0627', '\u0625': '\u0627', // alef with madda or hamza
  '\u0629': '\u0647', // teh marbuta as heh
  '\u0649': '\u064A', // alef maksura as yeh
};

String _fold(String s) => [
  for (final c in s.trim().toLowerCase().split(''))
    if (c != "'" && c != '\u2019') _folds[c] ?? c,
].join();

/// A searchable list of [wilayas]. The chosen code, null when left as it was.
Future<String?> showWilayaPicker(
  BuildContext context, {
  required List<WilayaDto> wilayas,
  required String? selected,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => _WilayaPicker(wilayas: wilayas, selected: selected),
  );
}

class _WilayaPicker extends StatefulWidget {
  const _WilayaPicker({required this.wilayas, required this.selected});

  final List<WilayaDto> wilayas;
  final String? selected;

  @override
  State<_WilayaPicker> createState() => _WilayaPickerState();
}

class _WilayaPickerState extends State<_WilayaPicker> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final found = widget.wilayas.where((w) => wilayaMatches(w, _query)).toList();
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.lg, 0, AppSpace.lg, AppSpace.sm),
            child: TextField(
              key: const Key('wilayaSearch'),
              autofocus: true,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(labelText: l.wilayaSearch, prefixIcon: const Icon(Icons.search)),
              onChanged: (q) => setState(() => _query = q),
            ),
          ),
          Expanded(
            child: found.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(AppSpace.lg),
                    child: Text(
                      l.wilayaNoMatch,
                      style: AppType.bodyMedium.copyWith(color: context.colors.inkMuted),
                    ),
                  )
                : ListView.builder(
                    itemCount: found.length,
                    itemBuilder: (context, i) {
                      final w = found[i];
                      final chosen = w.code == widget.selected;
                      return ListTile(
                        key: Key('wilaya-${w.code}'),
                        leading: Text(
                          w.code,
                          style: AppType.bodyMedium.copyWith(color: context.colors.inkSoft),
                        ),
                        title: Text(wilayaName(context, w)),
                        selected: chosen,
                        trailing: chosen ? const Icon(Icons.check) : null,
                        onTap: () => Navigator.of(context).pop(w.code),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
