import 'package:cloud_firestore/cloud_firestore.dart';

class TaskModel {
  final String   id;
  final String   title;
  final String   description;
  final String   priority;   // low | medium | high | urgent
  final String   status;     // pending | in_progress | completed
  final String   assignedTo;
  final String   assignedToName;
  final String   createdBy;
  final String   createdByName;
  final String   department;
  final DateTime dueDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  const TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.priority,
    required this.status,
    required this.assignedTo,
    required this.assignedToName,
    required this.createdBy,
    required this.createdByName,
    required this.department,
    required this.dueDate,
    required this.createdAt,
    required this.updatedAt,
  });

  factory TaskModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return TaskModel(
      id:             doc.id,
      title:          d['title']          ?? '',
      description:    d['description']    ?? '',
      priority:       d['priority']       ?? 'medium',
      status:         d['status']         ?? 'pending',
      assignedTo:     d['assignedTo']     ?? '',
      assignedToName: d['assignedToName'] ?? '',
      createdBy:      d['createdBy']      ?? '',
      createdByName:  d['createdByName']  ?? '',
      department:     d['department']     ?? '',
      dueDate:   (d['dueDate']   as Timestamp).toDate(),
      createdAt: (d['createdAt'] as Timestamp).toDate(),
      updatedAt: (d['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
    'title':          title,
    'description':    description,
    'priority':       priority,
    'status':         status,
    'assignedTo':     assignedTo,
    'assignedToName': assignedToName,
    'createdBy':      createdBy,
    'createdByName':  createdByName,
    'department':     department,
    'dueDate':        Timestamp.fromDate(dueDate),
    'createdAt':      Timestamp.fromDate(createdAt),
    'updatedAt':      Timestamp.fromDate(updatedAt),
  };

  bool get isOverdue =>
      status != 'completed' && dueDate.isBefore(DateTime.now());

  String get effectiveStatus {
    if (status == 'completed') return 'completed';
    return isOverdue ? 'expired' : status;
  }
}