import 'package:cloud_firestore/cloud_firestore.dart';

class FileMovement {
  final String fromUser;
  final String toUser;
  final String fromDept;
  final String toDept;
  final String remarks;
  final DateTime timestamp;

  FileMovement({
    required this.fromUser,
    required this.toUser,
    required this.fromDept,
    required this.toDept,
    required this.remarks,
    required this.timestamp,
  });

  factory FileMovement.fromMap(Map<String, dynamic> m) => FileMovement(
    fromUser:  m['fromUser']  ?? '',
    toUser:    m['toUser']    ?? '',
    fromDept:  m['fromDept']  ?? '',
    toDept:    m['toDept']    ?? '',
    remarks:   m['remarks']   ?? '',
    timestamp: (m['timestamp'] as Timestamp).toDate(),
  );

  Map<String, dynamic> toMap() => {
    'fromUser':  fromUser,
    'toUser':    toUser,
    'fromDept':  fromDept,
    'toDept':    toDept,
    'remarks':   remarks,
    'timestamp': Timestamp.fromDate(timestamp),
  };
}

class FileModel {
  final String  id;
  final String  title;
  final String  category;
  final String  description;
  final String  department;
  final String  status;
  final String  createdBy;
  final String  createdByName;
  final String? assignedTo;
  final String? assignedToName;
  final String? fileUrl;
  final String  qrData;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<FileMovement> movements;

  const FileModel({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.department,
    required this.status,
    required this.createdBy,
    required this.createdByName,
    required this.qrData,
    required this.createdAt,
    required this.updatedAt,
    this.assignedTo,
    this.assignedToName,
    this.fileUrl,
    this.movements = const [],
  });

  factory FileModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return FileModel(
      id:             doc.id,
      title:          d['title']          ?? '',
      category:       d['category']       ?? '',
      description:    d['description']    ?? '',
      department:     d['department']     ?? '',
      status:         d['status']         ?? 'pending',
      createdBy:      d['createdBy']      ?? '',
      createdByName:  d['createdByName']  ?? '',
      assignedTo:     d['assignedTo'],
      assignedToName: d['assignedToName'],
      fileUrl:        d['fileUrl'],
      qrData:         d['qrData']         ?? '',
      createdAt: (d['createdAt'] as Timestamp).toDate(),
      updatedAt: (d['updatedAt'] as Timestamp).toDate(),
      movements: (d['movements'] as List? ?? [])
          .map((m) => FileMovement.fromMap(m as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toMap() => {
    'title':          title,
    'category':       category,
    'description':    description,
    'department':     department,
    'status':         status,
    'createdBy':      createdBy,
    'createdByName':  createdByName,
    'assignedTo':     assignedTo,
    'assignedToName': assignedToName,
    'fileUrl':        fileUrl,
    'qrData':         qrData,
    'createdAt':      Timestamp.fromDate(createdAt),
    'updatedAt':      Timestamp.fromDate(updatedAt),
    'movements':      movements.map((m) => m.toMap()).toList(),
  };
}