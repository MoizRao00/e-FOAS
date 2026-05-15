
import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../models/letter_model.dart';
import '../../../providers/letter_provider.dart';

class LetterCard extends ConsumerWidget {
  final LetterModel  letter;
  final bool         isSelected;
  final VoidCallback onTap;

  const LetterCard({
    super.key,
    required this.letter,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final typeColor  = letter.type == 'inward'
        ? const Color(0xFF1B4F72)
        : const Color(0xFF8E44AD);
    final typeLabel  = letter.type == 'inward' ? 'INWARD' : 'OUTWARD';
    final statusMeta = _statusMeta(letter.status);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFEBF5FB) : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border(
            left: BorderSide(color: typeColor, width: 4),
            top:    BorderSide(color: isSelected ? const Color(0xFF2E86AB) : const Color(0xFFECF0F1)),
            right:  BorderSide(color: isSelected ? const Color(0xFF2E86AB) : const Color(0xFFECF0F1)),
            bottom: BorderSide(color: isSelected ? const Color(0xFF2E86AB) : const Color(0xFFECF0F1)),
          ),
          boxShadow: const [BoxShadow(color: Color(0x0A000000), blurRadius: 6, offset: Offset(0, 2))],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                // Type badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: typeColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(typeLabel,
                      style: TextStyle(color: typeColor, fontSize: 10,
                          fontWeight: FontWeight.bold, letterSpacing: 1)),
                ),
                const SizedBox(width: 8),
                // Diary number
                Text(letter.diaryNumber,
                    style: const TextStyle(fontSize: 11, color: Color(0xFF95A5A6))),
                const Spacer(),
                // Status badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: statusMeta.color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(statusMeta.label,
                      style: TextStyle(color: statusMeta.color,
                          fontSize: 11, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(width: 8),
                // Delete
                IconButton(
                  icon: const Icon(FluentIcons.delete, size: 14,
                      color: Color(0xFFE74C3C)),
                  onPressed: () async {
                    await ref.read(letterServiceProvider).deleteLetter(letter.id);
                    ref.read(selectedLetterIdProvider.notifier).state = null;
                  },
                ),
              ]),
              const SizedBox(height: 8),
              // Subject
              Text(letter.subject,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 4),
              // From → To
              Row(children: [
                const Icon(FluentIcons.contact, size: 12, color: Color(0xFF95A5A6)),
                const SizedBox(width: 4),
                Text('${letter.fromName} (${letter.fromDept})',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF7F8C8D))),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Icon(FluentIcons.forward, size: 12, color: Color(0xFF95A5A6)),
                ),
                Text('${letter.toName} (${letter.toDept})',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF7F8C8D))),
                const Spacer(),
                const Icon(FluentIcons.calendar, size: 12, color: Color(0xFF95A5A6)),
                const SizedBox(width: 4),
                Text(DateFormat('dd MMM yyyy').format(letter.createdAt),
                    style: const TextStyle(fontSize: 12, color: Color(0xFF7F8C8D))),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  static _StatusMeta _statusMeta(String s) => switch (s) {
    'pending'     => _StatusMeta('Pending',     const Color(0xFFE67E22)),
    'in_progress' => _StatusMeta('In Progress', const Color(0xFF2E86AB)),
    'completed'   => _StatusMeta('Completed',   const Color(0xFF27AE60)),
    _             => _StatusMeta('Pending',     const Color(0xFFE67E22)),
  };
}

class _StatusMeta {
  final String label;
  final Color  color;
  const _StatusMeta(this.label, this.color);
}