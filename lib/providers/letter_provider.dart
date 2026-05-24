import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/letter_model.dart';
import '../models/note_model.dart';
import '../services/letter_service.dart';

final letterServiceProvider =
Provider<LetterService>((ref) => LetterService());

class LetterFilter {
  final String? type;
  final String? status;
  const LetterFilter({this.type, this.status});

  LetterFilter copyWith({String? type, String? status}) {
    return LetterFilter(
      type: type ?? this.type,
      status: status ?? this.status,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LetterFilter &&
          runtimeType == other.runtimeType &&
          type == other.type &&
          status == other.status;

  @override
  int get hashCode => type.hashCode ^ status.hashCode;
}

final letterFilterProvider =
StateProvider<LetterFilter>((_) => const LetterFilter());

final lettersProvider = StreamProvider.autoDispose<List<LetterModel>>((ref) {
  final filter = ref.watch(letterFilterProvider);
  return ref.watch(letterServiceProvider).getLetters().map((list) {
    return list.where((l) {
      final matchType = filter.type == null || l.type == filter.type;
      final matchStatus = filter.status == null || l.status == filter.status;
      return matchType && matchStatus;
    }).toList();
  });
});

// Store only the ID to keep the selection in sync with the data stream
final selectedLetterIdProvider = StateProvider<String?>((_) => null);

final selectedLetterProvider = Provider.autoDispose<LetterModel?>((ref) {
  final id = ref.watch(selectedLetterIdProvider);
  if (id == null) return null;
  
  // Watch the letters stream and find the selected letter by ID
  final letters = ref.watch(lettersProvider).value ?? [];
  try {
    return letters.firstWhere((l) => l.id == id);
  } catch (_) {
    return null;
  }
});

// Notes stream for selected letter
final notesProvider =
StreamProvider.autoDispose.family<List<NoteModel>, String>((ref, letterId) {
  return ref.watch(letterServiceProvider).getNotes(letterId);
});
