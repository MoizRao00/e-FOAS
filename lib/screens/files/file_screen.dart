
import 'package:diary_despatch_system/screens/files/widget/file_card.dart';
import 'package:diary_despatch_system/screens/files/widget/file_detail_panal.dart';
import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../providers/file_provider.dart';
import 'dialogs/create_file_dialog.dart';

class FilesScreen extends ConsumerStatefulWidget {
  const FilesScreen({super.key});
  @override
  ConsumerState<FilesScreen> createState() => _FilesScreenState();
}

class _FilesScreenState extends ConsumerState<FilesScreen> {
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openCreateDialog() async {
    await showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss',
      barrierColor: Colors.black.withOpacity(0.5),
      transitionDuration: const Duration(milliseconds: 200),
      transitionBuilder: (ctx, anim, _, child) => FadeTransition(
        opacity: anim,
        child: ScaleTransition(scale: anim, child: child),
      ),
      pageBuilder: (ctx, _, __) =>  CreateFileDialog(),
    );
  }
  
  @override
  Widget build(BuildContext context) {
    final filesAsync   = ref.watch(filesProvider);
    final filter       = ref.watch(fileFilterProvider);
    final selectedFile = ref.watch(selectedFileProvider);

    return ScaffoldPage(
      header: PageHeader(
        title: const Text('File Management'),
        commandBar: CommandBar(
          mainAxisAlignment: MainAxisAlignment.end,
          primaryItems: [
            CommandBarButton(
              icon: const Icon(FluentIcons.add, size: 16),
              label: const Text('New File'),
              onPressed: _openCreateDialog,
            ),
          ],
        ),
      ),
      content: Column(
        children: [
          // ── Improved Toolbar ────────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(
              children: [
                // Search
                SizedBox(
                  width: 280,
                  child: TextBox(
                    controller: _searchCtrl,
                    placeholder: 'Search by Title or File ID...',
                    prefix: const Padding(
                      padding: EdgeInsets.only(left: 10),
                      child: Icon(FluentIcons.search, size: 14),
                    ),
                    onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
                  ),
                ),
                const SizedBox(width: 12),
                
                // Category Dropdown
                SizedBox(
                  width: 160,
                  child: ComboBox<String>(
                    placeholder: const Text('Category'),
                    isExpanded: true,
                    value: filter.category,
                    items: [
                      const ComboBoxItem(value: null, child: Text('All Categories')),
                      ...['General', 'Financial', 'HR', 'Legal', 'Technical'].map((c) => ComboBoxItem(
                        value: c,
                        child: Text(c),
                      )),
                    ],
                    onChanged: (v) => ref.read(fileFilterProvider.notifier).state = 
                        FileFilter(status: filter.status, category: v),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Divider(direction: Axis.vertical, style: DividerThemeData(verticalMargin: EdgeInsets.symmetric(vertical: 8))),
                ),
                
                // Status Pills
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _statusFilters.map((f) {
                        final active = filter.status == f.value;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: Button(
                            style: active
                                ? ButtonStyle(
                                    backgroundColor: WidgetStateProperty.all(const Color(0xFF1B4F72)),
                                    padding: WidgetStateProperty.all(const EdgeInsets.symmetric(horizontal: 16, vertical: 8)),
                                  )
                                : ButtonStyle(
                                    padding: WidgetStateProperty.all(const EdgeInsets.symmetric(horizontal: 16, vertical: 8)),
                                  ),
                            onPressed: () => ref.read(fileFilterProvider.notifier).state =
                                FileFilter(status: active ? null : f.value, category: filter.category),
                            child: Text(f.label,
                                style: TextStyle(
                                    color: active ? Colors.white : null,
                                    fontSize: 12,
                                    fontWeight: active ? FontWeight.bold : FontWeight.normal)),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Body ───────────────────────────────────────────────────────────
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isNarrow = constraints.maxWidth < 1000;

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // File List
                    Expanded(
                      child: filesAsync.when(
                        loading: () => const Center(child: ProgressRing()),
                        error: (e, _) => Center(child: Text('Error: $e')),
                        data: (files) {
                          final filtered = files.where((f) =>
                          _searchQuery.isEmpty ||
                              f.title.toLowerCase().contains(_searchQuery) ||
                              f.id.toLowerCase().contains(_searchQuery) ||
                              f.category.toLowerCase().contains(_searchQuery) ||
                              f.createdByName.toLowerCase().contains(_searchQuery)).toList();

                          if (filtered.isEmpty) {
                            return const Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(FluentIcons.folder, size: 56, color: Color(0xFFBDC3C7)),
                                  SizedBox(height: 12),
                                  Text('No files found',
                                      style: TextStyle(color: Color(0xFF95A5A6), fontSize: 15)),
                                ],
                              ),
                            );
                          }

                          return ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                            itemCount: filtered.length,
                            itemBuilder: (_, i) => FileCard(
                              file: filtered[i],
                              isSelected: !isNarrow && selectedFile?.id == filtered[i].id,
                              onTap: () {
                                ref.read(selectedFileProvider.notifier).state = filtered[i];
                                if (isNarrow) {
                                  showDialog(
                                    context: context,
                                    builder: (_) => ContentDialog(
                                      constraints: const BoxConstraints(maxWidth: 400),
                                      content: FileDetailPanel(file: filtered[i]),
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

                    // Detail Panel (only on wide screens)
                    if (!isNarrow && selectedFile != null)
                      FileDetailPanel(file: selectedFile),
                  ],
                );
              }
            ),
          ),
        ],
      ),
    );
  }

  static const _statusFilters = [
    (label: 'All',         value: null),
    (label: 'Pending',     value: AppConstants.statusPending),
    (label: 'In Progress', value: AppConstants.statusInProgress),
    (label: 'Completed',   value: AppConstants.statusCompleted),
    (label: 'Rejected',    value: AppConstants.statusRejected),
  ];
}
