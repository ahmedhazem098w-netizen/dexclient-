// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'DexAgency';

  @override
  String get loading => 'جاري التحميل...';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get cancel => 'إلغاء';

  @override
  String get confirm => 'تأكيد';

  @override
  String get save => 'حفظ';

  @override
  String get delete => 'حذف';

  @override
  String get close => 'إغلاق';

  @override
  String get back => 'رجوع';

  @override
  String get next => 'التالي';

  @override
  String get previous => 'السابق';

  @override
  String get search => 'بحث';

  @override
  String get filter => 'فلترة';

  @override
  String get all => 'الكل';

  @override
  String get yes => 'نعم';

  @override
  String get no => 'لا';

  @override
  String get ok => 'موافق';

  @override
  String get error => 'خطأ';

  @override
  String get success => 'نجاح';

  @override
  String get warning => 'تحذير';

  @override
  String get noData => 'لا توجد بيانات';

  @override
  String get noInternet => 'لا يوجد اتصال بالإنترنت';

  @override
  String get noInternetSubtitle => 'تحقق من الاتصال وأعد المحاولة';

  @override
  String get offlineBanner => 'لا يوجد اتصال — تعرض بيانات محفوظة';

  @override
  String lastUpdated(String time) {
    return 'آخر تحديث: $time';
  }

  @override
  String get loginTitle => 'تسجيل الدخول';

  @override
  String get loginSubtitle => 'أدخل بياناتك للوصول لحسابك';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get emailHint => 'example@email.com';

  @override
  String get password => 'كلمة المرور';

  @override
  String get passwordHint => 'أدخل كلمة المرور';

  @override
  String get forgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get login => 'تسجيل الدخول';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get logoutConfirm => 'هل تريد تسجيل الخروج؟';

  @override
  String get invalidEmail => 'بريد إلكتروني غير صحيح';

  @override
  String get invalidPassword => 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';

  @override
  String get loginFailed => 'البريد أو كلمة المرور غير صحيحة';

  @override
  String get notClientRole => 'هذا التطبيق مخصص للعملاء فقط';

  @override
  String get checkInternet => 'تحقق من اتصالك بالإنترنت';

  @override
  String get rateLimitError => 'حاولت كثيراً، انتظر قليلاً';

  @override
  String get emailNotVerified => 'يرجى تفعيل بريدك الإلكتروني';

  @override
  String get resetPasswordTitle => 'إعادة تعيين كلمة المرور';

  @override
  String get resetPasswordSubtitle =>
      'أدخل بريدك الإلكتروني لإرسال رابط الإعادة';

  @override
  String get resetPasswordSent => 'تم إرسال رابط الإعادة إلى بريدك';

  @override
  String get sendResetLink => 'إرسال الرابط';

  @override
  String get dashboard => 'الرئيسية';

  @override
  String welcome(String name) {
    return 'مرحباً، $name';
  }

  @override
  String todayDate(String date) {
    return 'اليوم $date';
  }

  @override
  String get pendingReview => 'مهام في انتظار مراجعتك';

  @override
  String get myRequests => 'طلباتي';

  @override
  String get newRequest => 'طلب جديد';

  @override
  String get viewAll => 'عرض الكل';

  @override
  String get noPendingTasks => 'لا توجد مهام معلقة للمراجعة';

  @override
  String get noRequests => 'لا توجد طلبات بعد';

  @override
  String get noRequestsSubtitle => 'ابدأ بإنشاء أول طلب';

  @override
  String get clientProfileMissing => 'تحذير: بيانات العميل غير مكتملة';

  @override
  String get tasks => 'المهام';

  @override
  String get totalTasks => 'إجمالي المهام';

  @override
  String get inProgress => 'قيد التنفيذ';

  @override
  String get completed => 'مكتملة/معتمدة';

  @override
  String get overdue => 'متأخرة';

  @override
  String get taskTitle => 'عنوان المهمة';

  @override
  String get taskDescription => 'الوصف';

  @override
  String get taskStatus => 'الحالة';

  @override
  String get taskPriority => 'الأولوية';

  @override
  String get taskType => 'نوع المهمة';

  @override
  String get taskDepartment => 'القسم';

  @override
  String get taskDeadline => 'الموعد النهائي';

  @override
  String get taskAttachments => 'المرفقات';

  @override
  String get taskComments => 'التعليقات';

  @override
  String get taskCreatedBy => 'المُنشئ';

  @override
  String get taskAssignedTo => 'المكلف';

  @override
  String get noTasks => 'لا توجد مهام حالياً';

  @override
  String get noTasksFilter => 'لا توجد نتائج مطابقة — جرب تغيير الفلاتر';

  @override
  String pageOf(int current, int total) {
    return 'صفحة $current من $total';
  }

  @override
  String get statusInProgress => 'جاري التنفيذ';

  @override
  String get statusReview => 'قيد المراجعة الداخلية';

  @override
  String get statusClientReview => 'في انتظار موافقتك ⭐';

  @override
  String get statusClientRevision => 'تحتاج تعديل';

  @override
  String get statusCompleted => 'مكتملة ✅';

  @override
  String get statusApproved => 'معتمدة ✅';

  @override
  String get statusNew => 'جديد';

  @override
  String get statusScheduled => 'مُجدول';

  @override
  String get statusCancelled => 'ملغي';

  @override
  String get priorityLow => 'منخفض';

  @override
  String get priorityMedium => 'متوسط';

  @override
  String get priorityHigh => 'عالي';

  @override
  String get priorityUrgent => 'عاجل';

  @override
  String get taskTypeVideo => 'فيديو';

  @override
  String get taskTypePhoto => 'تصوير';

  @override
  String get taskTypeEditing => 'مونتاج';

  @override
  String get taskTypeContent => 'محتوى';

  @override
  String get taskTypeGeneral => 'عام';

  @override
  String get departmentPhotography => 'Photography';

  @override
  String get departmentContent => 'Content';

  @override
  String get taskReview => 'مراجعة المهمة';

  @override
  String get approveTask => 'موافقة ✅';

  @override
  String get rejectTask => 'طلب تعديل ❌';

  @override
  String get revisionNotes => 'ملاحظات التعديل';

  @override
  String get revisionNotesHint => 'اكتب ملاحظاتك بالتفصيل...';

  @override
  String get revisionNotesMin => 'الملاحظات يجب أن تكون 10 أحرف على الأقل';

  @override
  String get approveConfirm => 'هل تريد الموافقة على هذه المهمة؟';

  @override
  String get rejectConfirm => 'هل تريد طلب تعديل على هذه المهمة؟';

  @override
  String get approveSuccess => 'تم الموافقة على المهمة بنجاح';

  @override
  String get rejectSuccess => 'تم إرسال طلب التعديل بنجاح';

  @override
  String get alreadyProcessed => 'تمت معالجة هذه المهمة مسبقاً';

  @override
  String get attachmentUnavailable => 'المرفق غير متوفر';

  @override
  String get noAttachments => 'لا توجد مرفقات';

  @override
  String get noComments => 'لا توجد تعليقات';

  @override
  String daysLeft(int days) {
    return 'باقي $days أيام';
  }

  @override
  String get overdueSuffix => 'متأخرة';

  @override
  String get revisions => 'المراجعات';

  @override
  String get totalRevisions => 'إجمالي المراجعات';

  @override
  String get processingRevisions => 'قيد المعالجة';

  @override
  String get withNotes => 'بها ملاحظات';

  @override
  String get noRevisions => 'لا توجد مراجعات معلقة ✅';

  @override
  String get clientNotes => 'ملاحظات العميل';

  @override
  String get projects => 'المشاريع';

  @override
  String get projectDetails => 'تفاصيل المشروع';

  @override
  String get noProjects => 'لا توجد مشاريع';

  @override
  String projectProgress(int percent) {
    return '$percent% مكتمل';
  }

  @override
  String get projectNotFound => 'المشروع غير موجود';

  @override
  String taskCount(int count) {
    return '$count مهمة';
  }

  @override
  String get account => 'حسابي';

  @override
  String get myPackage => 'الحزمة المشتركة';

  @override
  String get usedAmount => 'المبلغ المستخدم';

  @override
  String get remainingBalance => 'الرصيد المتبقي';

  @override
  String get noAccounts => 'لا توجد حزم مشتركة';

  @override
  String get noTransactions => 'لا توجد معاملات بعد';

  @override
  String get debtWarning => 'رصيدك سلبي';

  @override
  String get expiredBadge => 'منتهية';

  @override
  String get transactionHistory => 'سجل المعاملات';

  @override
  String get income => 'إيراد';

  @override
  String get expense => 'مصروف';

  @override
  String get amount => 'المبلغ';

  @override
  String get currency => 'ج.م';

  @override
  String get requests => 'الطلبات';

  @override
  String get createRequest => 'إنشاء طلب جديد';

  @override
  String get requestTitle => 'عنوان الطلب';

  @override
  String get requestTitleHint => 'اكتب عنوان الطلب';

  @override
  String get requestDescription => 'الوصف';

  @override
  String get requestDescriptionHint => 'اشرح طلبك بالتفصيل...';

  @override
  String get requestDepartment => 'القسم';

  @override
  String get requestType => 'نوع الطلب';

  @override
  String get newTask => 'مهمة جديدة';

  @override
  String get modification => 'تعديل';

  @override
  String get requestProject => 'المشروع (اختياري)';

  @override
  String get requestDeadline => 'الموعد المطلوب (اختياري)';

  @override
  String get requestStatus => 'حالة الطلب';

  @override
  String get pendingApproval => 'معلقة';

  @override
  String get approved => 'موافق عليها';

  @override
  String get rejected => 'مرفوضة';

  @override
  String get submitRequest => 'إرسال الطلب';

  @override
  String get requestSent => 'تم إرسال طلبك بنجاح';

  @override
  String get requestFailed => 'فشل إرسال الطلب';

  @override
  String get titleTooShort => 'العنوان يجب أن يكون 3 أحرف على الأقل';

  @override
  String get descriptionTooShort => 'الوصف يجب أن يكون 10 أحرف على الأقل';

  @override
  String get noTeamLeader =>
      'لا يوجد مسؤول متاح لهذا القسم حالياً. يرجى التواصل مع الدعم.';

  @override
  String get duplicateRequest => 'هذا الطلب أُرسل مسبقاً';

  @override
  String get rejectionReason => 'سبب الرفض';

  @override
  String get noRequesterHistory => 'لا توجد طلبات سابقة';

  @override
  String get schedule => 'الجدول';

  @override
  String get noSchedule => 'لا توجد مواعيد هذا الشهر';

  @override
  String get noScheduleDay => 'لا مواعيد لهذا اليوم';

  @override
  String get today => 'اليوم';

  @override
  String get location => 'الموقع';

  @override
  String get companyName => 'اسم الشركة';

  @override
  String get scheduleDetails => 'تفاصيل الموعد';

  @override
  String get teamMembers => 'أعضاء الفريق';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get markAllRead => 'تحديد الكل كمقروء';

  @override
  String get noNotifications => 'لا توجد إشعارات';

  @override
  String get markAsRead => 'تحديد كمقروء';

  @override
  String get settings => 'الإعدادات';

  @override
  String get language => 'اللغة';

  @override
  String get arabic => 'العربية';

  @override
  String get english => 'English';

  @override
  String get appearance => 'المظهر';

  @override
  String get darkMode => 'الوضع الداكن';

  @override
  String get lightMode => 'الوضع الفاتح';

  @override
  String get pushNotifications => 'الإشعارات المنبثقة';

  @override
  String get notificationSound => 'صوت الإشعار';

  @override
  String get biometricAuth => 'المصادقة البيومترية';

  @override
  String get biometricAuthSubtitle => 'استخدم بصمة الإصبع أو Face ID للدخول';

  @override
  String get appVersion => 'إصدار التطبيق';

  @override
  String get aboutApp => 'عن التطبيق';

  @override
  String get support => 'الدعم الفني';

  @override
  String get forceUpdateTitle => 'تحديث مطلوب';

  @override
  String get forceUpdateMessage =>
      'يوجد تحديث جديد للتطبيق. يرجى التحديث للاستمرار.';

  @override
  String get optionalUpdateTitle => 'تحديث متاح';

  @override
  String get optionalUpdateMessage =>
      'يوجد إصدار جديد من التطبيق. هل تريد التحديث الآن؟';

  @override
  String get updateNow => 'تحديث الآن';

  @override
  String get updateLater => 'لاحقاً';

  @override
  String get biometricReason => 'يرجى التحقق من هويتك للوصول للتطبيق';

  @override
  String get biometricFailed => 'فشل التحقق البيومتري';

  @override
  String get offlineMode => 'وضع عدم الاتصال';

  @override
  String get offlineModeMessage => 'التطبيق يعمل بآخر بيانات محفوظة';

  @override
  String get syncNow => 'مزامنة الآن';

  @override
  String attachmentCount(int count) {
    return '$count مرفق';
  }

  @override
  String commentCount(int count) {
    return '$count تعليق';
  }

  @override
  String get openExternal => 'فتح بالتطبيق الخارجي';

  @override
  String get downloadFile => 'تحميل';

  @override
  String get shareFile => 'مشاركة';

  @override
  String imageCount(int current, int total) {
    return '$current / $total';
  }
}
