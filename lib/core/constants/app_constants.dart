class AppConstants {
  static const String appName     = 'e-FOAS';
  static const String appFullName = 'e-Filing & Office Automation System';
  static const String organization = 'Punjab Information Technology Board';

  // Firestore collections
  static const String colUsers         = 'users';
  static const String colFiles         = 'files';
  static const String colLetters       = 'letters';
  static const String colTasks         = 'tasks';
  static const String colMeetings      = 'meetings';
  static const String colNotifications = 'notifications';
  static const String colAudit         = 'audit_trail';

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