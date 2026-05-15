import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/constants/app_constants.dart';
import '../../../models/file_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/file_provider.dart';
import '../dialogs/forward_file_dialog.dart';

class FileDetailPanel extends ConsumerWidget {
  final FileModel file;
  const FileDetailPanel({super.key, required this.file});

  void _openForwardDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => ForwardFileDialog(file: file),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider).valueOrNull;

    return Container(
      width: 320,
      margin: const EdgeInsets.fromLTRB(0, 0, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(color: Color(0x0F000000), blurRadius: 10),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Color(0xFF1B4F72),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(children: [
              const Icon(FluentIcons.document, color: Colors.white, size: 16),
              const SizedBox(width: 8),
              const Expanded(
                child: Text('File Details',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
              IconButton(
                icon: const Icon(FluentIcons.chrome_close, color: Colors.white, size: 12),
                onPressed: () =>
                ref.read(selectedFileProvider.notifier).state = null,
              ),
            ]),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // QR Code
                  Center(
                    child: Column(children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xFFECF0F1), width: 2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: QrImageView(
                          data: file.qrData,
                          version: QrVersions.auto,
                          size: 140,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text('Scan to verify document',
                          style: TextStyle(fontSize: 11, color: Color(0xFF95A5A6))),
                    ]),
                  ),
                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 12),

                  // File info
                  _InfoRow(label: 'Title',       value: file.title),
                  _InfoRow(label: 'Category',    value: file.category),
                  _InfoRow(label: 'Department',  value: file.department),
                  _InfoRow(label: 'Created By',  value: file.createdByName),
                  _InfoRow(label: 'Assigned To', value: file.assignedToName ?? 'Unassigned'),
                  _InfoRow(label: 'Created',
                      value: DateFormat('dd MMM yyyy – HH:mm').format(file.createdAt)),

                  if (file.description.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    const Text('Description',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
                            color: Color(0xFF7F8C8D))),
                    const SizedBox(height: 4),
                    Text(file.description,
                        style: const TextStyle(fontSize: 13, color: Color(0xFF2C3E50))),
                  ],

                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 12),

                  // Actions
                  Row(
                    children: [
                      const Text('Actions',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
                              color: Color(0xFF7F8C8D))),
                      const Spacer(),
                      Button(
                        onPressed: () => _openForwardDialog(context),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(FluentIcons.forward, size: 12),
                            SizedBox(width: 6),
                            Text('Forward', style: TextStyle(fontSize: 12)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    _StatusButton(
                      label: 'In Progress', color: const Color(0xFF2E86AB),
                      onPressed: () => ref.read(fileServiceProvider)
                          .updateStatus(
                            id: file.id, 
                            status: AppConstants.statusInProgress,
                            title: file.title,
                            userId: currentUser?.uid ?? '',
                            userName: currentUser?.name ?? '',
                          ),
                    ),
                    _StatusButton(
                      label: 'Complete', color: const Color(0xFF27AE60),
                      onPressed: () => ref.read(fileServiceProvider)
                          .updateStatus(
                            id: file.id, 
                            status: AppConstants.statusCompleted,
                            title: file.title,
                            userId: currentUser?.uid ?? '',
                            userName: currentUser?.name ?? '',
                          ),
                    ),
                  ]),

                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 12),

                  // History
                  const Text('Movement History',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
                          color: Color(0xFF7F8C8D))),
                  const SizedBox(height: 8),
                  if (file.movements.isEmpty)
                    const Text('No movement history recorded.',
                        style: TextStyle(fontSize: 11, color: Color(0xFF95A5A6)))
                  else
                    ...file.movements.reversed.map((m) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8F9FA),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFECF0F1)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(m.fromUser, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                                const Icon(FluentIcons.chevron_right, size: 8),
                                Text(m.toUser, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                                const Spacer(),
                                Text(DateFormat('dd MMM').format(m.timestamp), style: const TextStyle(fontSize: 10, color: Color(0xFF95A5A6))),
                              ],
                            ),
                            if (m.remarks.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(m.remarks, style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic)),
                            ],
                          ],
                        ),
                      ),
                    )),

                  if (file.fileUrl != null) ...[
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: Button(
                        onPressed: () {},
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(FluentIcons.download, size: 14),
                            SizedBox(width: 6),
                            Text('Download Attachment'),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label, value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(
        width: 90,
        child: Text(label,
            style: const TextStyle(fontSize: 11, color: Color(0xFF95A5A6),
                fontWeight: FontWeight.w600)),
      ),
      Expanded(
        child: Text(value,
            style: const TextStyle(fontSize: 12, color: Color(0xFF2C3E50))),
      ),
    ]),
  );
}

class _StatusButton extends StatelessWidget {
  final String label;
  final Color  color;
  final VoidCallback onPressed;
  const _StatusButton({required this.label, required this.color, required this.onPressed});

  @override
  Widget build(BuildContext context) => Button(
    style: ButtonStyle(
      backgroundColor: WidgetStateProperty.all(color.withValues(alpha: 0.1)),
    ),
    onPressed: onPressed,
    child: Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
  );
}