class AppConstants {
  static const String appName     = 'E-FAS';
  static const String appFullName = 'E-filing Automation System';
  static const String organization = 'Private Digital Office';

  // Firestore collections
  static const String colUsers         = 'users';
  static const String colFiles         = 'files';
  static const String colLetters       = 'letters';
  static const String colTasks         = 'tasks';
  static const String colMeetings      = 'meetings';
  static const String colNotifications = 'notifications';
  static const String colAudit         = 'audit_trail';
  static const String colCounters      = 'counters';

  // Roles
  static const String roleAdmin   = 'admin';
  static const String roleOfficer = 'officer';
  static const String roleViewer  = 'viewer';

  // Statuses
  static const String statusPending    = 'pending';
  static const String statusInProgress = 'in_progress';
  static const String statusCompleted  = 'completed';
  static const String statusRejected   = 'rejected';
}