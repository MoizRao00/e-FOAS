
import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/utils/pdf_generator.dart';
import '../../../models/letter_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/letter_provider.dart';

class LetterDetailPanel extends ConsumerStatefulWidget {
  final LetterModel letter;
  const LetterDetailPanel({super.key, required this.letter});

  @override
  ConsumerState<LetterDetailPanel> createState() => _LetterDetailPanelState();
}

class _LetterDetailPanelState extends ConsumerState<LetterDetailPanel> {
  final _noteCtrl = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _addNote() async {
    if (_noteCtrl.text.trim().isEmpty) return;
    final user = ref.read(currentUserProvider).valueOrNull;
    if (user == null) return;

    setState(() => _submitting = true);
    try {
      await ref.read(letterServiceProvider).addNote(
        letterId:      widget.letter.id,
        content:       _noteCtrl.text.trim(),
        createdBy:     user.uid,
        createdByName: user.name,
        createdByRole: user.role,
      );
      _noteCtrl.clear();
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final notesAsync = ref.watch(notesProvider(widget.letter.id));
    final typeColor  = widget.letter.type == 'inward'
        ? const Color(0xFF1B4F72)
        : const Color(0xFF8E44AD);

    return Container(
      width: 360,
      margin: const EdgeInsets.fromLTRB(0, 0, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Color(0x0F000000), blurRadius: 10)],
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: typeColor,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(children: [
              const Icon(FluentIcons.mail, color: Colors.white, size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.letter.diaryNumber,
                        style: const TextStyle(color: Color(0xCCFFFFFF), fontSize: 11)),
                    Text(widget.letter.subject,
                        style: const TextStyle(color: Colors.white,
                            fontWeight: FontWeight.bold, fontSize: 13),
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(FluentIcons.print, color: Colors.white, size: 14),
                onPressed: () {
                  final notes = notesAsync.valueOrNull ?? [];
                  PdfGenerator.generateNoteSheet(widget.letter, notes);
                },
              ),
              IconButton(
                icon: const Icon(FluentIcons.chrome_close, color: Colors.white, size: 12),
                onPressed: () =>
                ref.read(selectedLetterIdProvider.notifier).state = null,
              ),
            ]),
          ),

          Expanded(
            child: Column(
              children: [
                // Letter info
                Container(
                  padding: const EdgeInsets.all(14),
                  color: const Color(0xFFF8F9FA),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _InfoRow('From', '${widget.letter.fromName} • ${widget.letter.fromDept}'),
                      _InfoRow('To',   '${widget.letter.toName} • ${widget.letter.toDept}'),
                      _InfoRow('Date', DateFormat('dd MMM yyyy – HH:mm').format(widget.letter.createdAt)),
                      if (widget.letter.body.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        const Text('Content',
                            style: TextStyle(fontSize: 11,
                                color: Color(0xFF95A5A6), fontWeight: FontWeight.w600)),
                        const SizedBox(height: 4),
                        Text(widget.letter.body,
                            style: const TextStyle(fontSize: 12, color: Color(0xFF2C3E50))),
                      ],
                    ],
                  ),
                ),

                const Divider(),

                // e-Noting header
                const Padding(
                  padding: EdgeInsets.fromLTRB(14, 8, 14, 4),
                  child: Row(children: [
                    Icon(FluentIcons.edit, size: 14, color: Color(0xFF1B4F72)),
                    SizedBox(width: 6),
                    Text('e-Noting',
                        style: TextStyle(fontWeight: FontWeight.bold,
                            color: Color(0xFF1B4F72), fontSize: 13)),
                  ]),
                ),

                // Notes list
                Expanded(
                  child: notesAsync.when(
                    loading: () => const Center(child: ProgressRing()),
                    error: (e, _) => Center(child: Text('Error: $e')),
                    data: (notes) {
                      if (notes.isEmpty) {
                        return const Center(
                          child: Text('No notes yet.\nAdd the first note below.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Color(0xFF95A5A6), fontSize: 12)),
                        );
                      }
                      return ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        itemCount: notes.length,
                        itemBuilder: (_, i) {
                          final note = notes[i];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF0F7FF),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFFD6EAF8)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(children: [
                                  Container(
                                    width: 28, height: 28,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF1B4F72),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Center(
                                      child: Text(
                                        note.createdByName.isNotEmpty
                                            ? note.createdByName[0].toUpperCase()
                                            : '?',
                                        style: const TextStyle(color: Colors.white,
                                            fontWeight: FontWeight.bold, fontSize: 12),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(note.createdByName,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w600, fontSize: 12)),
                                        Text(note.createdByRole.toUpperCase(),
                                            style: const TextStyle(
                                                fontSize: 10, color: Color(0xFF95A5A6),
                                                letterSpacing: 0.5)),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    DateFormat('dd MMM, HH:mm').format(note.createdAt),
                                    style: const TextStyle(fontSize: 10, color: Color(0xFF95A5A6)),
                                  ),
                                ]),
                                const SizedBox(height: 8),
                                Text(note.content,
                                    style: const TextStyle(
                                        fontSize: 13, color: Color(0xFF2C3E50))),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),

                // Add note input
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: Color(0xFFECF0F1))),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextBox(
                          controller: _noteCtrl,
                          placeholder: 'Add a note...',
                          maxLines: 2,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Button(
                        style: ButtonStyle(
                          backgroundColor: WidgetStateProperty.all(
                              const Color(0xFF1B4F72)),
                        ),
                        onPressed: _submitting ? null : _addNote,
                        child: _submitting
                            ? const SizedBox(width: 14, height: 14,
                            child: ProgressRing(strokeWidth: 2))
                            : const Icon(FluentIcons.send, size: 14,
                            color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label, value;
  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Row(children: [
      SizedBox(width: 40,
          child: Text(label,
              style: const TextStyle(fontSize: 11,
                  color: Color(0xFF95A5A6), fontWeight: FontWeight.w600))),
      Expanded(child: Text(value,
          style: const TextStyle(fontSize: 12, color: Color(0xFF2C3E50)))),
    ]),
  );
}