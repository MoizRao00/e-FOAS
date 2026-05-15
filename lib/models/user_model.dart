import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String role;
  final String department;
  final String designation;
  final DateTime createdAt;
  final bool isActive;

  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    required this.department,
    required this.designation,
    required this.createdAt,
    this.isActive = true,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid:         doc.id,
      name:        d['name']        ?? '',
      email:       d['email']       ?? '',
      role:        d['role']        ?? 'viewer',
      department:  d['department']  ?? '',
      designation: d['designation'] ?? '',
      createdAt:   (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isActive:    d['isActive']    ?? true,
    );
  }

  Map<String, dynamic> toMap() => {
    'name':        name,
    'email':       email,
    'role':        role,
    'department':  department,
    'designation': designation,
    'createdAt':   Timestamp.fromDate(createdAt),
    'isActive':    isActive,
  };

  UserModel copyWith({String? name, String? role, String? department,
    String? designation, bool? isActive}) {
    return UserModel(
      uid: uid, email: email, createdAt: createdAt,
      name:        name        ?? this.name,
      role:        role        ?? this.role,
      department:  department  ?? this.department,
      designation: designation ?? this.designation,
      isActive:    isActive    ?? this.isActive,
    );
  }
}