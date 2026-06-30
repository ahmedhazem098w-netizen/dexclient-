// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'DexAgency';

  @override
  String get loading => 'Loading...';

  @override
  String get retry => 'Retry';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get close => 'Close';

  @override
  String get back => 'Back';

  @override
  String get next => 'Next';

  @override
  String get previous => 'Previous';

  @override
  String get search => 'Search';

  @override
  String get filter => 'Filter';

  @override
  String get all => 'All';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get ok => 'OK';

  @override
  String get error => 'Error';

  @override
  String get success => 'Success';

  @override
  String get warning => 'Warning';

  @override
  String get noData => 'No data available';

  @override
  String get noInternet => 'No internet connection';

  @override
  String get noInternetSubtitle => 'Check your connection and try again';

  @override
  String get offlineBanner => 'Offline — showing cached data';

  @override
  String lastUpdated(String time) {
    return 'Last updated: $time';
  }

  @override
  String get loginTitle => 'Sign In';

  @override
  String get loginSubtitle => 'Enter your credentials to access your account';

  @override
  String get email => 'Email';

  @override
  String get emailHint => 'example@email.com';

  @override
  String get password => 'Password';

  @override
  String get passwordHint => 'Enter your password';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get login => 'Sign In';

  @override
  String get logout => 'Sign Out';

  @override
  String get logoutConfirm => 'Are you sure you want to sign out?';

  @override
  String get invalidEmail => 'Invalid email address';

  @override
  String get invalidPassword => 'Password must be at least 6 characters';

  @override
  String get loginFailed => 'Invalid email or password';

  @override
  String get notClientRole => 'This app is for clients only';

  @override
  String get checkInternet => 'Check your internet connection';

  @override
  String get rateLimitError => 'Too many attempts, please wait';

  @override
  String get emailNotVerified => 'Please verify your email address';

  @override
  String get resetPasswordTitle => 'Reset Password';

  @override
  String get resetPasswordSubtitle =>
      'Enter your email to receive a reset link';

  @override
  String get resetPasswordSent => 'Reset link sent to your email';

  @override
  String get sendResetLink => 'Send Reset Link';

  @override
  String get dashboard => 'Dashboard';

  @override
  String welcome(String name) {
    return 'Welcome, $name';
  }

  @override
  String todayDate(String date) {
    return 'Today $date';
  }

  @override
  String get pendingReview => 'Tasks Awaiting Your Review';

  @override
  String get myRequests => 'My Requests';

  @override
  String get newRequest => 'New Request';

  @override
  String get viewAll => 'View All';

  @override
  String get noPendingTasks => 'No tasks pending review';

  @override
  String get noRequests => 'No requests yet';

  @override
  String get noRequestsSubtitle => 'Start by creating your first request';

  @override
  String get clientProfileMissing => 'Warning: client profile is incomplete';

  @override
  String get tasks => 'Tasks';

  @override
  String get totalTasks => 'Total Tasks';

  @override
  String get inProgress => 'In Progress';

  @override
  String get completed => 'Completed/Approved';

  @override
  String get overdue => 'Overdue';

  @override
  String get taskTitle => 'Task Title';

  @override
  String get taskDescription => 'Description';

  @override
  String get taskStatus => 'Status';

  @override
  String get taskPriority => 'Priority';

  @override
  String get taskType => 'Task Type';

  @override
  String get taskDepartment => 'Department';

  @override
  String get taskDeadline => 'Deadline';

  @override
  String get taskAttachments => 'Attachments';

  @override
  String get taskComments => 'Comments';

  @override
  String get taskCreatedBy => 'Created By';

  @override
  String get taskAssignedTo => 'Assigned To';

  @override
  String get noTasks => 'No tasks at the moment';

  @override
  String get noTasksFilter => 'No matching results — try changing filters';

  @override
  String pageOf(int current, int total) {
    return 'Page $current of $total';
  }

  @override
  String get statusInProgress => 'In Progress';

  @override
  String get statusReview => 'Internal Review';

  @override
  String get statusClientReview => 'Awaiting Your Approval ⭐';

  @override
  String get statusClientRevision => 'Needs Revision';

  @override
  String get statusCompleted => 'Completed ✅';

  @override
  String get statusApproved => 'Approved ✅';

  @override
  String get statusNew => 'New';

  @override
  String get statusScheduled => 'Scheduled';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get priorityLow => 'Low';

  @override
  String get priorityMedium => 'Medium';

  @override
  String get priorityHigh => 'High';

  @override
  String get priorityUrgent => 'Urgent';

  @override
  String get taskTypeVideo => 'Video';

  @override
  String get taskTypePhoto => 'Photo';

  @override
  String get taskTypeEditing => 'Editing';

  @override
  String get taskTypeContent => 'Content';

  @override
  String get taskTypeGeneral => 'General';

  @override
  String get departmentPhotography => 'Photography';

  @override
  String get departmentContent => 'Content';

  @override
  String get taskReview => 'Review Task';

  @override
  String get approveTask => 'Approve ✅';

  @override
  String get rejectTask => 'Request Revision ❌';

  @override
  String get revisionNotes => 'Revision Notes';

  @override
  String get revisionNotesHint => 'Describe your revision in detail...';

  @override
  String get revisionNotesMin => 'Notes must be at least 10 characters';

  @override
  String get approveConfirm => 'Are you sure you want to approve this task?';

  @override
  String get rejectConfirm => 'Are you sure you want to request a revision?';

  @override
  String get approveSuccess => 'Task approved successfully';

  @override
  String get rejectSuccess => 'Revision request sent successfully';

  @override
  String get alreadyProcessed => 'This task has already been processed';

  @override
  String get attachmentUnavailable => 'Attachment not available';

  @override
  String get noAttachments => 'No attachments';

  @override
  String get noComments => 'No comments';

  @override
  String daysLeft(int days) {
    return '$days days left';
  }

  @override
  String get overdueSuffix => 'Overdue';

  @override
  String get revisions => 'Revisions';

  @override
  String get totalRevisions => 'Total Revisions';

  @override
  String get processingRevisions => 'In Processing';

  @override
  String get withNotes => 'With Notes';

  @override
  String get noRevisions => 'No pending revisions ✅';

  @override
  String get clientNotes => 'Client Notes';

  @override
  String get projects => 'Projects';

  @override
  String get projectDetails => 'Project Details';

  @override
  String get noProjects => 'No projects found';

  @override
  String projectProgress(int percent) {
    return '$percent% complete';
  }

  @override
  String get projectNotFound => 'Project not found';

  @override
  String taskCount(int count) {
    return '$count tasks';
  }

  @override
  String get account => 'My Account';

  @override
  String get myPackage => 'Subscribed Package';

  @override
  String get usedAmount => 'Used Amount';

  @override
  String get remainingBalance => 'Remaining Balance';

  @override
  String get noAccounts => 'No active packages';

  @override
  String get noTransactions => 'No transactions yet';

  @override
  String get debtWarning => 'Your balance is negative';

  @override
  String get expiredBadge => 'Expired';

  @override
  String get transactionHistory => 'Transaction History';

  @override
  String get income => 'Income';

  @override
  String get expense => 'Expense';

  @override
  String get amount => 'Amount';

  @override
  String get currency => 'EGP';

  @override
  String get requests => 'Requests';

  @override
  String get createRequest => 'Create New Request';

  @override
  String get requestTitle => 'Request Title';

  @override
  String get requestTitleHint => 'Enter request title';

  @override
  String get requestDescription => 'Description';

  @override
  String get requestDescriptionHint => 'Describe your request in detail...';

  @override
  String get requestDepartment => 'Department';

  @override
  String get requestType => 'Request Type';

  @override
  String get newTask => 'New Task';

  @override
  String get modification => 'Modification';

  @override
  String get requestProject => 'Project (optional)';

  @override
  String get requestDeadline => 'Requested Deadline (optional)';

  @override
  String get requestStatus => 'Request Status';

  @override
  String get pendingApproval => 'Pending';

  @override
  String get approved => 'Approved';

  @override
  String get rejected => 'Rejected';

  @override
  String get submitRequest => 'Submit Request';

  @override
  String get requestSent => 'Request submitted successfully';

  @override
  String get requestFailed => 'Failed to submit request';

  @override
  String get titleTooShort => 'Title must be at least 3 characters';

  @override
  String get descriptionTooShort =>
      'Description must be at least 10 characters';

  @override
  String get noTeamLeader =>
      'No team leader available for this department. Please contact support.';

  @override
  String get duplicateRequest => 'This request was already submitted';

  @override
  String get rejectionReason => 'Rejection Reason';

  @override
  String get noRequesterHistory => 'No previous requests';

  @override
  String get schedule => 'Schedule';

  @override
  String get noSchedule => 'No appointments this month';

  @override
  String get noScheduleDay => 'No appointments on this day';

  @override
  String get today => 'Today';

  @override
  String get location => 'Location';

  @override
  String get companyName => 'Company Name';

  @override
  String get scheduleDetails => 'Appointment Details';

  @override
  String get teamMembers => 'Team Members';

  @override
  String get notifications => 'Notifications';

  @override
  String get markAllRead => 'Mark All as Read';

  @override
  String get noNotifications => 'No notifications';

  @override
  String get markAsRead => 'Mark as Read';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get arabic => 'Arabic';

  @override
  String get english => 'English';

  @override
  String get appearance => 'Appearance';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get lightMode => 'Light Mode';

  @override
  String get pushNotifications => 'Push Notifications';

  @override
  String get notificationSound => 'Notification Sound';

  @override
  String get biometricAuth => 'Biometric Authentication';

  @override
  String get biometricAuthSubtitle => 'Use fingerprint or Face ID to unlock';

  @override
  String get appVersion => 'App Version';

  @override
  String get aboutApp => 'About App';

  @override
  String get support => 'Support';

  @override
  String get forceUpdateTitle => 'Update Required';

  @override
  String get forceUpdateMessage =>
      'A new version is available. Please update to continue.';

  @override
  String get optionalUpdateTitle => 'Update Available';

  @override
  String get optionalUpdateMessage =>
      'A new version of the app is available. Update now?';

  @override
  String get updateNow => 'Update Now';

  @override
  String get updateLater => 'Later';

  @override
  String get biometricReason => 'Please verify your identity to access the app';

  @override
  String get biometricFailed => 'Biometric verification failed';

  @override
  String get offlineMode => 'Offline Mode';

  @override
  String get offlineModeMessage => 'Showing last cached data';

  @override
  String get syncNow => 'Sync Now';

  @override
  String attachmentCount(int count) {
    return '$count attachment(s)';
  }

  @override
  String commentCount(int count) {
    return '$count comment(s)';
  }

  @override
  String get openExternal => 'Open with external app';

  @override
  String get downloadFile => 'Download';

  @override
  String get shareFile => 'Share';

  @override
  String imageCount(int current, int total) {
    return '$current / $total';
  }
}
