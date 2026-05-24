
import 'package:diary_despatch_system/screens/letters/widget/letter_card.dart';
import 'package:diary_despatch_system/screens/letters/widget/letter_detail_panel.dart';
import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/letter_provider.dart';
import 'dialogs/create_letter_dialog.dart';

class LettersScreen extends ConsumerStatefulWidget {
  const LettersScreen({super.key});
  @override
  ConsumerState<LettersScreen> createState() => _LettersScreenState();
}

class _LettersScreenState extends ConsumerState<LettersScreen> {
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openCreateDialog() {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss',
      barrierColor: Colors.black.withValues(alpha: 0.5),
      transitionDuration: const Duration(milliseconds: 200),
      transitionBuilder: (ctx, anim, _, child) =>
          FadeTransition(opacity: anim, child: child),
      pageBuilder: (ctx, _, __) => const CreateLetterDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lettersAsync   = ref.watch(lettersProvider);
    final filter         = ref.watch(letterFilterProvider);
    final selectedLetter = ref.watch(selectedLetterProvider);

    return ScaffoldPage(
      header: PageHeader(
        title: const Text('Letters & e-Noting'),
        commandBar: CommandBar(
          mainAxisAlignment: MainAxisAlignment.end,
          primaryItems: [
            CommandBarButton(
              icon: const Icon(FluentIcons.add),
              label: const Text('New Letter'),
              onPressed: _openCreateDialog,
            ),
          ],
        ),
      ),
      content: Column(
        children: [
          // ── Toolbar ──────────────────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(
              children: [
                SizedBox(
                  width: 280,
                  child: TextBox(
                    controller: _searchCtrl,
                    placeholder: 'Search letters...',
                    prefix: const Padding(
                      padding: EdgeInsets.only(left: 8),
                      child: Icon(FluentIcons.search, size: 14),
                    ),
                    onChanged: (v) =>
                        setState(() => _searchQuery = v.toLowerCase()),
                  ),
                ),
                const SizedBox(width: 12),
                ..._typeFilters.map((f) {
                  final active = filter.type == f.value;
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: Button(
                      style: active
                          ? ButtonStyle(
                        backgroundColor: WidgetStateProperty.all(
                            f.value == 'inward'
                                ? const Color(0xFF1B4F72)
                                : const Color(0xFF8E44AD)),
                      )
                          : null,
                      onPressed: () =>
                      ref.read(letterFilterProvider.notifier).update(
                        (s) => s.copyWith(type: active ? null : f.value)
                      ),
                      child: Text(f.label,
                          style: TextStyle(
                              color: active ? Colors.white : null,
                              fontSize: 12)),
                    ),
                  );
                }),
                const SizedBox(width: 12),
                // Status Filter
                SizedBox(
                  width: 150,
                  child: ComboBox<String>(
                    placeholder: const Text('Status'),
                    isExpanded: true,
                    value: filter.status,
                    items: [
                      const ComboBoxItem(value: null, child: Text('All Statuses')),
                      ...['pending', 'in_progress', 'completed'].map((s) => ComboBoxItem(
                        value: s,
                        child: Text(s.replaceAll('_', ' ').toUpperCase()),
                      )),
                    ],
                    onChanged: (v) => ref.read(letterFilterProvider.notifier).update(
                      (s) => s.copyWith(status: v)
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Body ─────────────────────────────────────────────────────────────
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isNarrow = constraints.maxWidth < 1000;

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Letter list
                    Expanded(
                      child: lettersAsync.when(
                        loading: () => const Center(child: ProgressRing()),
                        error: (e, _) => Center(child: Text('Error: $e')),
                        data: (letters) {
                          final filtered = letters
                              .where((l) =>
                          _searchQuery.isEmpty ||
                              l.subject.toLowerCase().contains(_searchQuery) ||
                              l.fromName.toLowerCase().contains(_searchQuery) ||
                              l.diaryNumber.toLowerCase().contains(_searchQuery))
                              .toList();

                          if (filtered.isEmpty) {
                            return const Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(FluentIcons.mail, size: 56,
                                      color: Color(0xFFBDC3C7)),
                                  SizedBox(height: 12),
                                  Text('No letters found',
                                      style: TextStyle(
                                          color: Color(0xFF95A5A6), fontSize: 15)),
                                ],
                              ),
                            );
                          }

                          return ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                            itemCount: filtered.length,
                            itemBuilder: (_, i) => LetterCard(
                              letter: filtered[i],
                              isSelected: !isNarrow && selectedLetter?.id == filtered[i].id,
                              onTap: () {
                                ref.read(selectedLetterIdProvider.notifier).state = filtered[i].id;
                                if (isNarrow) {
                                  showDialog(
                                    context: context,
                                    builder: (_) => ContentDialog(
                                      constraints: const BoxConstraints(maxWidth: 400),
                                      content: LetterDetailPanel(letter: filtered[i]),
                                      actions: [
                                        Button(
                                          child: const Text('Close'),
                                          onPressed: () => Navigator.pop(context),
                                        ),
                                      ],
                                    ),
                                  );
                                }
                              },
                            ),
                          );
                        },
                      ),
                    ),

                    // Detail panel (only on wide screens)
                    if (!isNarrow && selectedLetter != null)
                      LetterDetailPanel(letter: selectedLetter),
                  ],
                );
              }
            ),
          ),
        ],
      ),
    );
  }

  static const _typeFilters = [
    (label: 'All',     value: null),
    (label: 'Inward',  value: 'inward'),
    (label: 'Outward', value: 'outward'),
  ];
}