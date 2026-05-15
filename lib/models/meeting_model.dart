import 'package:cloud_firestore/cloud_firestore.dart';

class MeetingModel {
  final String       id;
  final String       title;
  final DateTime     dateTime;
  final String       venue;
  final String       agenda;
  final String       minutes;
  final List<String> participants;
  final String       status; // scheduled | completed | cancelled
  final String       createdBy;
  final String       createdByName;
  final DateTime     createdAt;

  const MeetingModel({
    required this.id,
    required this.title,
    required this.dateTime,
    required this.venue,
    required this.agenda,
    required this.minutes,
    required this.participants,
    required this.status,
    required this.createdBy,
    required this.createdByName,
    required this.createdAt,
  });

  factory MeetingModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return MeetingModel(
      id:            doc.id,
      title:         d['title']         ?? '',
      venue:         d['venue']         ?? '',
      agenda:        d['agenda']        ?? '',
      minutes:       d['minutes']       ?? '',
      status:        d['status']        ?? 'scheduled',
      createdBy:     d['createdBy']     ?? '',
      createdByName: d['createdByName'] ?? '',
      participants:  List<String>.from(d['participants'] ?? []),
      dateTime:  (d['dateTime']  as Timestamp).toDate(),
      createdAt: (d['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
    'title':         title,
    'venue':         venue,
    'agenda':        agenda,
    'minutes':       minutes,
    'status':        status,
    'createdBy':     createdBy,
    'createdByName': createdByName,
    'participants':  participants,
    'dateTime':      Timestamp.fromDate(dateTime),
    'createdAt':     Timestamp.fromDate(createdAt),
  };
}