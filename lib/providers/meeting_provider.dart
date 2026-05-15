import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/meeting_model.dart';
import '../services/meeting_service.dart';

final meetingServiceProvider =
Provider<MeetingService>((ref) => MeetingService());

final meetingsProvider = StreamProvider<List<MeetingModel>>((ref) {
  return ref.watch(meetingServiceProvider).getMeetings();
});

final selectedMeetingProvider = StateProvider<MeetingModel?>((_) => null);