import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/file_model.dart';
import '../services/file_service.dart';

final fileServiceProvider = Provider<FileService>((ref) => FileService());

// Active filters
class FileFilter {
  final String? status;
  final String? category;
  const FileFilter({this.status, this.category});
}

final fileFilterProvider = StateProvider<FileFilter>((_) => const FileFilter());

// Files stream (reacts to filter changes)
final filesProvider = StreamProvider<List<FileModel>>((ref) {
  final filter = ref.watch(fileFilterProvider);
  return ref.watch(fileServiceProvider).getFiles().map((list) {
    return list.where((f) {
      final matchStatus = filter.status == null || f.status == filter.status;
      final matchCategory = filter.category == null || f.category == filter.category;
      return matchStatus && matchCategory;
    }).toList();
  });
});

// Selected file for detail panel
final selectedFileProvider = StateProvider<FileModel?>((_) => null);