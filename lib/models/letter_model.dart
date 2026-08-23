import 'package:cloud_firestore/cloud_firestore.dart';

class LetterModel {
  final String  id;
  final String  diaryNumber;
  final String  subject;
  final String  body;
  final String  type;         // 'inward' | 'outward'
  final String  fromName;
  final String  fromDept;
  final String  toName;
  final String  toDept;
  final String  status;       // 'pending' | 'in_progress' | 'completed'
  final String  createdBy;
  final String  createdByName;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? dueDate;

  const LetterModel({
    required this.id,
    required this.diaryNumber,
    required this.subject,
    required this.body,
    required this.type,
    required this.fromName,
    required this.fromDept,
    required this.toName,
    required this.toDept,
    required this.status,
    required this.createdBy,
    required this.createdByName,
    required this.createdAt,
    required this.updatedAt,
    this.dueDate,
  });

  factory LetterModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return LetterModel(
      id:            doc.id,
      diaryNumber:   d['diaryNumber']   ?? '',
      subject:       d['subject']       ?? '',
      body:          d['body']          ?? '',
      type:          d['type']          ?? 'inward',
      fromName:      d['fromName']      ?? '',
      fromDept:      d['fromDept']      ?? '',
      toName:        d['toName']        ?? '',
      toDept:        d['toDept']        ?? '',
      status:        d['status']        ?? 'pending',
      createdBy:     d['createdBy']     ?? '',
      createdByName: d['createdByName'] ?? '',
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (d['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      dueDate: d['dueDate'] != null ? (d['dueDate'] as Timestamp).toDate() : null,
    );
  }

  Map<String, dynamic> toMap() => {
    'diaryNumber':   diaryNumber,
    'subject':       subject,
    'body':          body,
    'type':          type,
    'fromName':      fromName,
    'fromDept':      fromDept,
    'toName':        toName,
    'toDept':        toDept,
    'status':        status,
    'createdBy':     createdBy,
    'createdByName': createdByName,
    'createdAt':     Timestamp.fromDate(createdAt),
    'updatedAt':     Timestamp.fromDate(updatedAt),
    'dueDate':       dueDate != null ? Timestamp.fromDate(dueDate!) : null,
  };

  bool get isExpired =>
      status != 'completed' && dueDate != null && dueDate!.isBefore(DateTime.now());

  String get effectiveStatus {
    if (status == 'completed') return 'completed';
    return isExpired ? 'expired' : status;
  }
}