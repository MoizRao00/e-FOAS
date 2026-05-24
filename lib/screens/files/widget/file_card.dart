import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../models/file_model.dart';
import '../../../providers/file_provider.dart';

class FileCard extends ConsumerWidget {
  final FileModel file;
  final bool      isSelected;
  final VoidCallback onTap;

  const FileCard({
    super.key,
    required this.file,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = FluentTheme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final status = _statusMeta(file.status);

    final cardColor = isSelected 
        ? (isDark ? const Color(0xFF1F3D4D) : const Color(0xFFEBF5FB))
        : (isDark ? const Color(0xFF333333) : Colors.white);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Container(
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(color: status.color, width: 6), // Thicker accent
                top:    BorderSide(color: isSelected ? const Color(0xFF2E86AB) : (isDark ? const Color(0xFF444444) : const Color(0xFFECF0F1))),
                right:  BorderSide(color: isSelected ? const Color(0xFF2E86AB) : (isDark ? const Color(0xFF444444) : const Color(0xFFECF0F1))),
                bottom: BorderSide(color: isSelected ? const Color(0xFF2E86AB) : (isDark ? const Color(0xFF444444) : const Color(0xFFECF0F1))),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  // File Icon & ID
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 48, height: 48,
                        decoration: BoxDecoration(
                          color: status.color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(FluentIcons.document, color: status.color, size: 24),
                      ),
                    ],
                  ),
                  const SizedBox(width: 16),

                  // File Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(file.id, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: status.color, letterSpacing: 1)),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(file.title,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                  maxLines: 1, overflow: TextOverflow.ellipsis),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            _Meta(icon: FluentIcons.folder,  text: file.category),
                            const SizedBox(width: 14),
                            _Meta(icon: FluentIcons.contact, text: file.createdByName),
                            const SizedBox(width: 14),
                            _Meta(icon: FluentIcons.calendar,
                                text: DateFormat('dd MMM yyyy').format(file.createdAt)),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Status & Actions
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      _Badge(label: status.label, color: status.color),
                      const SizedBox(width: 12),
                      IconButton(
                        icon: Icon(FluentIcons.delete, size: 16, 
                            color: const Color(0xFFE74C3C).withValues(alpha: 0.8)),
                        onPressed: () async {
                          await ref.read(fileServiceProvider).deleteFile(file.id);
                          ref.read(selectedFileProvider.notifier).state = null;
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static _StatusMeta _statusMeta(String status) => switch (status) {
    'pending'     => _StatusMeta('Pending',     const Color(0xFFE67E22)),
    'in_progress' => _StatusMeta('In Progress', const Color(0xFF2E86AB)),
    'completed'   => _StatusMeta('Completed',   const Color(0xFF27AE60)),
    'rejected'    => _StatusMeta('Rejected',    const Color(0xFFE74C3C)),
    _             => _StatusMeta('Unknown',     const Color(0xFF95A5A6)),
  };
}

class _StatusMeta {
  final String label;
  final Color  color;
  const _StatusMeta(this.label, this.color);
}

class _Badge extends StatelessWidget {
  final String label;
  final Color  color;
  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
  );
}

class _Meta extends StatelessWidget {
  final IconData icon;
  final String   text;
  const _Meta({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) => Row(children: [
    Icon(icon, size: 12, color: const Color(0xFF95A5A6)),
    const SizedBox(width: 4),
    Text(text, style: const TextStyle(fontSize: 12, color: Color(0xFF7F8C8D))),
  ]);
}

class _ActionBtn extends StatelessWidget {
  final IconData   icon;
  final Color      color;
  final String     tooltip;
  final VoidCallback onPressed;
  const _ActionBtn({required this.icon, required this.color,
    required this.tooltip, required this.onPressed});

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: IconButton(
      icon: Icon(icon, size: 16, color: color),
      onPressed: onPressed,
    ),
  );
}
