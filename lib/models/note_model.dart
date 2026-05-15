import 'package:cloud_firestore/cloud_firestore.dart';

class NoteModel {
  final String   id;
  final String   letterId;
  final String   content;
  final String   createdBy;
  final String   createdByName;
  final String   createdByRole;
  final DateTime createdAt;

  const NoteModel({
    required this.id,
    required this.letterId,
    required this.content,
    required this.createdBy,
    required this.createdByName,
    required this.createdByRole,
    required this.createdAt,
  });

  factory NoteModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return NoteModel(
      id:            doc.id,
      letterId:      d['letterId']      ?? '',
      content:       d['content']       ?? '',
      createdBy:     d['createdBy']     ?? '',
      createdByName: d['createdByName'] ?? '',
      createdByRole: d['createdByRole'] ?? '',
      createdAt: (d['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
    'letterId':      letterId,
    'content':       content,
    'createdBy':     createdBy,
    'createdByName': createdByName,
    'createdByRole': createdByRole,
    'createdAt':     Timestamp.fromDate(createdAt),
  };
}