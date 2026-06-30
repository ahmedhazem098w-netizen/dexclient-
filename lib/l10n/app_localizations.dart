import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en')
  ];

  /// App title
  ///
  /// In ar, this message translates to:
  /// **'DexAgency'**
  String get appName;

  /// No description provided for @loading.
  ///
  /// In ar, this message translates to:
  /// **'جاري التحميل...'**
  String get loading;

  /// No description provided for @retry.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد'**
  String get confirm;

  /// No description provided for @save.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get delete;

  /// No description provided for @close.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق'**
  String get close;

  /// No description provided for @back.
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get back;

  /// No description provided for @next.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get next;

  /// No description provided for @previous.
  ///
  /// In ar, this message translates to:
  /// **'السابق'**
  String get previous;

  /// No description provided for @search.
  ///
  /// In ar, this message translates to:
  /// **'بحث'**
  String get search;

  /// No description provided for @filter.
  ///
  /// In ar, this message translates to:
  /// **'فلترة'**
  String get filter;

  /// No description provided for @all.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get all;

  /// No description provided for @yes.
  ///
  /// In ar, this message translates to:
  /// **'نعم'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In ar, this message translates to:
  /// **'لا'**
  String get no;

  /// No description provided for @ok.
  ///
  /// In ar, this message translates to:
  /// **'موافق'**
  String get ok;

  /// No description provided for @error.
  ///
  /// In ar, this message translates to:
  /// **'خطأ'**
  String get error;

  /// No description provided for @success.
  ///
  /// In ar, this message translates to:
  /// **'نجاح'**
  String get success;

  /// No description provided for @warning.
  ///
  /// In ar, this message translates to:
  /// **'تحذير'**
  String get warning;

  /// No description provided for @noData.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد بيانات'**
  String get noData;

  /// No description provided for @noInternet.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال بالإنترنت'**
  String get noInternet;

  /// No description provided for @noInternetSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'تحقق من الاتصال وأعد المحاولة'**
  String get noInternetSubtitle;

  /// No description provided for @offlineBanner.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال — تعرض بيانات محفوظة'**
  String get offlineBanner;

  /// Last updated timestamp
  ///
  /// In ar, this message translates to:
  /// **'آخر تحديث: {time}'**
  String lastUpdated(String time);

  /// No description provided for @loginTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'أدخل بياناتك للوصول لحسابك'**
  String get loginSubtitle;

  /// No description provided for @email.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get email;

  /// No description provided for @emailHint.
  ///
  /// In ar, this message translates to:
  /// **'example@email.com'**
  String get emailHint;

  /// No description provided for @password.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور'**
  String get password;

  /// No description provided for @passwordHint.
  ///
  /// In ar, this message translates to:
  /// **'أدخل كلمة المرور'**
  String get passwordHint;

  /// No description provided for @forgotPassword.
  ///
  /// In ar, this message translates to:
  /// **'نسيت كلمة المرور؟'**
  String get forgotPassword;

  /// No description provided for @login.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get login;

  /// No description provided for @logout.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get logout;

  /// No description provided for @logoutConfirm.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد تسجيل الخروج؟'**
  String get logoutConfirm;

  /// No description provided for @invalidEmail.
  ///
  /// In ar, this message translates to:
  /// **'بريد إلكتروني غير صحيح'**
  String get invalidEmail;

  /// No description provided for @invalidPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور يجب أن تكون 6 أحرف على الأقل'**
  String get invalidPassword;

  /// No description provided for @loginFailed.
  ///
  /// In ar, this message translates to:
  /// **'البريد أو كلمة المرور غير صحيحة'**
  String get loginFailed;

  /// No description provided for @notClientRole.
  ///
  /// In ar, this message translates to:
  /// **'هذا التطبيق مخصص للعملاء فقط'**
  String get notClientRole;

  /// No description provided for @checkInternet.
  ///
  /// In ar, this message translates to:
  /// **'تحقق من اتصالك بالإنترنت'**
  String get checkInternet;

  /// No description provided for @rateLimitError.
  ///
  /// In ar, this message translates to:
  /// **'حاولت كثيراً، انتظر قليلاً'**
  String get rateLimitError;

  /// No description provided for @emailNotVerified.
  ///
  /// In ar, this message translates to:
  /// **'يرجى تفعيل بريدك الإلكتروني'**
  String get emailNotVerified;

  /// No description provided for @resetPasswordTitle.
  ///
  /// In ar, this message translates to:
  /// **'إعادة تعيين كلمة المرور'**
  String get resetPasswordTitle;

  /// No description provided for @resetPasswordSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'أدخل بريدك الإلكتروني لإرسال رابط الإعادة'**
  String get resetPasswordSubtitle;

  /// No description provided for @resetPasswordSent.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال رابط الإعادة إلى بريدك'**
  String get resetPasswordSent;

  /// No description provided for @sendResetLink.
  ///
  /// In ar, this message translates to:
  /// **'إرسال الرابط'**
  String get sendResetLink;

  /// No description provided for @dashboard.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get dashboard;

  /// No description provided for @welcome.
  ///
  /// In ar, this message translates to:
  /// **'مرحباً، {name}'**
  String welcome(String name);

  /// No description provided for @todayDate.
  ///
  /// In ar, this message translates to:
  /// **'اليوم {date}'**
  String todayDate(String date);

  /// No description provided for @pendingReview.
  ///
  /// In ar, this message translates to:
  /// **'مهام في انتظار مراجعتك'**
  String get pendingReview;

  /// No description provided for @myRequests.
  ///
  /// In ar, this message translates to:
  /// **'طلباتي'**
  String get myRequests;

  /// No description provided for @newRequest.
  ///
  /// In ar, this message translates to:
  /// **'طلب جديد'**
  String get newRequest;

  /// No description provided for @viewAll.
  ///
  /// In ar, this message translates to:
  /// **'عرض الكل'**
  String get viewAll;

  /// No description provided for @noPendingTasks.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مهام معلقة للمراجعة'**
  String get noPendingTasks;

  /// No description provided for @noRequests.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد طلبات بعد'**
  String get noRequests;

  /// No description provided for @noRequestsSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ بإنشاء أول طلب'**
  String get noRequestsSubtitle;

  /// No description provided for @clientProfileMissing.
  ///
  /// In ar, this message translates to:
  /// **'تحذير: بيانات العميل غير مكتملة'**
  String get clientProfileMissing;

  /// No description provided for @tasks.
  ///
  /// In ar, this message translates to:
  /// **'المهام'**
  String get tasks;

  /// No description provided for @totalTasks.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي المهام'**
  String get totalTasks;

  /// No description provided for @inProgress.
  ///
  /// In ar, this message translates to:
  /// **'قيد التنفيذ'**
  String get inProgress;

  /// No description provided for @completed.
  ///
  /// In ar, this message translates to:
  /// **'مكتملة/معتمدة'**
  String get completed;

  /// No description provided for @overdue.
  ///
  /// In ar, this message translates to:
  /// **'متأخرة'**
  String get overdue;

  /// No description provided for @taskTitle.
  ///
  /// In ar, this message translates to:
  /// **'عنوان المهمة'**
  String get taskTitle;

  /// No description provided for @taskDescription.
  ///
  /// In ar, this message translates to:
  /// **'الوصف'**
  String get taskDescription;

  /// No description provided for @taskStatus.
  ///
  /// In ar, this message translates to:
  /// **'الحالة'**
  String get taskStatus;

  /// No description provided for @taskPriority.
  ///
  /// In ar, this message translates to:
  /// **'الأولوية'**
  String get taskPriority;

  /// No description provided for @taskType.
  ///
  /// In ar, this message translates to:
  /// **'نوع المهمة'**
  String get taskType;

  /// No description provided for @taskDepartment.
  ///
  /// In ar, this message translates to:
  /// **'القسم'**
  String get taskDepartment;

  /// No description provided for @taskDeadline.
  ///
  /// In ar, this message translates to:
  /// **'الموعد النهائي'**
  String get taskDeadline;

  /// No description provided for @taskAttachments.
  ///
  /// In ar, this message translates to:
  /// **'المرفقات'**
  String get taskAttachments;

  /// No description provided for @taskComments.
  ///
  /// In ar, this message translates to:
  /// **'التعليقات'**
  String get taskComments;

  /// No description provided for @taskCreatedBy.
  ///
  /// In ar, this message translates to:
  /// **'المُنشئ'**
  String get taskCreatedBy;

  /// No description provided for @taskAssignedTo.
  ///
  /// In ar, this message translates to:
  /// **'المكلف'**
  String get taskAssignedTo;

  /// No description provided for @noTasks.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مهام حالياً'**
  String get noTasks;

  /// No description provided for @noTasksFilter.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد نتائج مطابقة — جرب تغيير الفلاتر'**
  String get noTasksFilter;

  /// No description provided for @pageOf.
  ///
  /// In ar, this message translates to:
  /// **'صفحة {current} من {total}'**
  String pageOf(int current, int total);

  /// No description provided for @statusInProgress.
  ///
  /// In ar, this message translates to:
  /// **'جاري التنفيذ'**
  String get statusInProgress;

  /// No description provided for @statusReview.
  ///
  /// In ar, this message translates to:
  /// **'قيد المراجعة الداخلية'**
  String get statusReview;

  /// No description provided for @statusClientReview.
  ///
  /// In ar, this message translates to:
  /// **'في انتظار موافقتك ⭐'**
  String get statusClientReview;

  /// No description provided for @statusClientRevision.
  ///
  /// In ar, this message translates to:
  /// **'تحتاج تعديل'**
  String get statusClientRevision;

  /// No description provided for @statusCompleted.
  ///
  /// In ar, this message translates to:
  /// **'مكتملة ✅'**
  String get statusCompleted;

  /// No description provided for @statusApproved.
  ///
  /// In ar, this message translates to:
  /// **'معتمدة ✅'**
  String get statusApproved;

  /// No description provided for @statusNew.
  ///
  /// In ar, this message translates to:
  /// **'جديد'**
  String get statusNew;

  /// No description provided for @statusScheduled.
  ///
  /// In ar, this message translates to:
  /// **'مُجدول'**
  String get statusScheduled;

  /// No description provided for @statusCancelled.
  ///
  /// In ar, this message translates to:
  /// **'ملغي'**
  String get statusCancelled;

  /// No description provided for @priorityLow.
  ///
  /// In ar, this message translates to:
  /// **'منخفض'**
  String get priorityLow;

  /// No description provided for @priorityMedium.
  ///
  /// In ar, this message translates to:
  /// **'متوسط'**
  String get priorityMedium;

  /// No description provided for @priorityHigh.
  ///
  /// In ar, this message translates to:
  /// **'عالي'**
  String get priorityHigh;

  /// No description provided for @priorityUrgent.
  ///
  /// In ar, this message translates to:
  /// **'عاجل'**
  String get priorityUrgent;

  /// No description provided for @taskTypeVideo.
  ///
  /// In ar, this message translates to:
  /// **'فيديو'**
  String get taskTypeVideo;

  /// No description provided for @taskTypePhoto.
  ///
  /// In ar, this message translates to:
  /// **'تصوير'**
  String get taskTypePhoto;

  /// No description provided for @taskTypeEditing.
  ///
  /// In ar, this message translates to:
  /// **'مونتاج'**
  String get taskTypeEditing;

  /// No description provided for @taskTypeContent.
  ///
  /// In ar, this message translates to:
  /// **'محتوى'**
  String get taskTypeContent;

  /// No description provided for @taskTypeGeneral.
  ///
  /// In ar, this message translates to:
  /// **'عام'**
  String get taskTypeGeneral;

  /// No description provided for @departmentPhotography.
  ///
  /// In ar, this message translates to:
  /// **'Photography'**
  String get departmentPhotography;

  /// No description provided for @departmentContent.
  ///
  /// In ar, this message translates to:
  /// **'Content'**
  String get departmentContent;

  /// No description provided for @taskReview.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة المهمة'**
  String get taskReview;

  /// No description provided for @approveTask.
  ///
  /// In ar, this message translates to:
  /// **'موافقة ✅'**
  String get approveTask;

  /// No description provided for @rejectTask.
  ///
  /// In ar, this message translates to:
  /// **'طلب تعديل ❌'**
  String get rejectTask;

  /// No description provided for @revisionNotes.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات التعديل'**
  String get revisionNotes;

  /// No description provided for @revisionNotesHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب ملاحظاتك بالتفصيل...'**
  String get revisionNotesHint;

  /// No description provided for @revisionNotesMin.
  ///
  /// In ar, this message translates to:
  /// **'الملاحظات يجب أن تكون 10 أحرف على الأقل'**
  String get revisionNotesMin;

  /// No description provided for @approveConfirm.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد الموافقة على هذه المهمة؟'**
  String get approveConfirm;

  /// No description provided for @rejectConfirm.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد طلب تعديل على هذه المهمة؟'**
  String get rejectConfirm;

  /// No description provided for @approveSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم الموافقة على المهمة بنجاح'**
  String get approveSuccess;

  /// No description provided for @rejectSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال طلب التعديل بنجاح'**
  String get rejectSuccess;

  /// No description provided for @alreadyProcessed.
  ///
  /// In ar, this message translates to:
  /// **'تمت معالجة هذه المهمة مسبقاً'**
  String get alreadyProcessed;

  /// No description provided for @attachmentUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'المرفق غير متوفر'**
  String get attachmentUnavailable;

  /// No description provided for @noAttachments.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مرفقات'**
  String get noAttachments;

  /// No description provided for @noComments.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد تعليقات'**
  String get noComments;

  /// No description provided for @daysLeft.
  ///
  /// In ar, this message translates to:
  /// **'باقي {days} أيام'**
  String daysLeft(int days);

  /// No description provided for @overdueSuffix.
  ///
  /// In ar, this message translates to:
  /// **'متأخرة'**
  String get overdueSuffix;

  /// No description provided for @revisions.
  ///
  /// In ar, this message translates to:
  /// **'المراجعات'**
  String get revisions;

  /// No description provided for @totalRevisions.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي المراجعات'**
  String get totalRevisions;

  /// No description provided for @processingRevisions.
  ///
  /// In ar, this message translates to:
  /// **'قيد المعالجة'**
  String get processingRevisions;

  /// No description provided for @withNotes.
  ///
  /// In ar, this message translates to:
  /// **'بها ملاحظات'**
  String get withNotes;

  /// No description provided for @noRevisions.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مراجعات معلقة ✅'**
  String get noRevisions;

  /// No description provided for @clientNotes.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات العميل'**
  String get clientNotes;

  /// No description provided for @projects.
  ///
  /// In ar, this message translates to:
  /// **'المشاريع'**
  String get projects;

  /// No description provided for @projectDetails.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل المشروع'**
  String get projectDetails;

  /// No description provided for @noProjects.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مشاريع'**
  String get noProjects;

  /// No description provided for @projectProgress.
  ///
  /// In ar, this message translates to:
  /// **'{percent}% مكتمل'**
  String projectProgress(int percent);

  /// No description provided for @projectNotFound.
  ///
  /// In ar, this message translates to:
  /// **'المشروع غير موجود'**
  String get projectNotFound;

  /// No description provided for @taskCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} مهمة'**
  String taskCount(int count);

  /// No description provided for @account.
  ///
  /// In ar, this message translates to:
  /// **'حسابي'**
  String get account;

  /// No description provided for @myPackage.
  ///
  /// In ar, this message translates to:
  /// **'الحزمة المشتركة'**
  String get myPackage;

  /// No description provided for @usedAmount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ المستخدم'**
  String get usedAmount;

  /// No description provided for @remainingBalance.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد المتبقي'**
  String get remainingBalance;

  /// No description provided for @noAccounts.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد حزم مشتركة'**
  String get noAccounts;

  /// No description provided for @noTransactions.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد معاملات بعد'**
  String get noTransactions;

  /// No description provided for @debtWarning.
  ///
  /// In ar, this message translates to:
  /// **'رصيدك سلبي'**
  String get debtWarning;

  /// No description provided for @expiredBadge.
  ///
  /// In ar, this message translates to:
  /// **'منتهية'**
  String get expiredBadge;

  /// No description provided for @transactionHistory.
  ///
  /// In ar, this message translates to:
  /// **'سجل المعاملات'**
  String get transactionHistory;

  /// No description provided for @income.
  ///
  /// In ar, this message translates to:
  /// **'إيراد'**
  String get income;

  /// No description provided for @expense.
  ///
  /// In ar, this message translates to:
  /// **'مصروف'**
  String get expense;

  /// No description provided for @amount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ'**
  String get amount;

  /// No description provided for @currency.
  ///
  /// In ar, this message translates to:
  /// **'ج.م'**
  String get currency;

  /// No description provided for @requests.
  ///
  /// In ar, this message translates to:
  /// **'الطلبات'**
  String get requests;

  /// No description provided for @createRequest.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء طلب جديد'**
  String get createRequest;

  /// No description provided for @requestTitle.
  ///
  /// In ar, this message translates to:
  /// **'عنوان الطلب'**
  String get requestTitle;

  /// No description provided for @requestTitleHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب عنوان الطلب'**
  String get requestTitleHint;

  /// No description provided for @requestDescription.
  ///
  /// In ar, this message translates to:
  /// **'الوصف'**
  String get requestDescription;

  /// No description provided for @requestDescriptionHint.
  ///
  /// In ar, this message translates to:
  /// **'اشرح طلبك بالتفصيل...'**
  String get requestDescriptionHint;

  /// No description provided for @requestDepartment.
  ///
  /// In ar, this message translates to:
  /// **'القسم'**
  String get requestDepartment;

  /// No description provided for @requestType.
  ///
  /// In ar, this message translates to:
  /// **'نوع الطلب'**
  String get requestType;

  /// No description provided for @newTask.
  ///
  /// In ar, this message translates to:
  /// **'مهمة جديدة'**
  String get newTask;

  /// No description provided for @modification.
  ///
  /// In ar, this message translates to:
  /// **'تعديل'**
  String get modification;

  /// No description provided for @requestProject.
  ///
  /// In ar, this message translates to:
  /// **'المشروع (اختياري)'**
  String get requestProject;

  /// No description provided for @requestDeadline.
  ///
  /// In ar, this message translates to:
  /// **'الموعد المطلوب (اختياري)'**
  String get requestDeadline;

  /// No description provided for @requestStatus.
  ///
  /// In ar, this message translates to:
  /// **'حالة الطلب'**
  String get requestStatus;

  /// No description provided for @pendingApproval.
  ///
  /// In ar, this message translates to:
  /// **'معلقة'**
  String get pendingApproval;

  /// No description provided for @approved.
  ///
  /// In ar, this message translates to:
  /// **'موافق عليها'**
  String get approved;

  /// No description provided for @rejected.
  ///
  /// In ar, this message translates to:
  /// **'مرفوضة'**
  String get rejected;

  /// No description provided for @submitRequest.
  ///
  /// In ar, this message translates to:
  /// **'إرسال الطلب'**
  String get submitRequest;

  /// No description provided for @requestSent.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال طلبك بنجاح'**
  String get requestSent;

  /// No description provided for @requestFailed.
  ///
  /// In ar, this message translates to:
  /// **'فشل إرسال الطلب'**
  String get requestFailed;

  /// No description provided for @titleTooShort.
  ///
  /// In ar, this message translates to:
  /// **'العنوان يجب أن يكون 3 أحرف على الأقل'**
  String get titleTooShort;

  /// No description provided for @descriptionTooShort.
  ///
  /// In ar, this message translates to:
  /// **'الوصف يجب أن يكون 10 أحرف على الأقل'**
  String get descriptionTooShort;

  /// No description provided for @noTeamLeader.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد مسؤول متاح لهذا القسم حالياً. يرجى التواصل مع الدعم.'**
  String get noTeamLeader;

  /// No description provided for @duplicateRequest.
  ///
  /// In ar, this message translates to:
  /// **'هذا الطلب أُرسل مسبقاً'**
  String get duplicateRequest;

  /// No description provided for @rejectionReason.
  ///
  /// In ar, this message translates to:
  /// **'سبب الرفض'**
  String get rejectionReason;

  /// No description provided for @noRequesterHistory.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد طلبات سابقة'**
  String get noRequesterHistory;

  /// No description provided for @schedule.
  ///
  /// In ar, this message translates to:
  /// **'الجدول'**
  String get schedule;

  /// No description provided for @noSchedule.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مواعيد هذا الشهر'**
  String get noSchedule;

  /// No description provided for @noScheduleDay.
  ///
  /// In ar, this message translates to:
  /// **'لا مواعيد لهذا اليوم'**
  String get noScheduleDay;

  /// No description provided for @today.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get today;

  /// No description provided for @location.
  ///
  /// In ar, this message translates to:
  /// **'الموقع'**
  String get location;

  /// No description provided for @companyName.
  ///
  /// In ar, this message translates to:
  /// **'اسم الشركة'**
  String get companyName;

  /// No description provided for @scheduleDetails.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل الموعد'**
  String get scheduleDetails;

  /// No description provided for @teamMembers.
  ///
  /// In ar, this message translates to:
  /// **'أعضاء الفريق'**
  String get teamMembers;

  /// No description provided for @notifications.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get notifications;

  /// No description provided for @markAllRead.
  ///
  /// In ar, this message translates to:
  /// **'تحديد الكل كمقروء'**
  String get markAllRead;

  /// No description provided for @noNotifications.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد إشعارات'**
  String get noNotifications;

  /// No description provided for @markAsRead.
  ///
  /// In ar, this message translates to:
  /// **'تحديد كمقروء'**
  String get markAsRead;

  /// No description provided for @settings.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get language;

  /// No description provided for @arabic.
  ///
  /// In ar, this message translates to:
  /// **'العربية'**
  String get arabic;

  /// No description provided for @english.
  ///
  /// In ar, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @appearance.
  ///
  /// In ar, this message translates to:
  /// **'المظهر'**
  String get appearance;

  /// No description provided for @darkMode.
  ///
  /// In ar, this message translates to:
  /// **'الوضع الداكن'**
  String get darkMode;

  /// No description provided for @lightMode.
  ///
  /// In ar, this message translates to:
  /// **'الوضع الفاتح'**
  String get lightMode;

  /// No description provided for @pushNotifications.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات المنبثقة'**
  String get pushNotifications;

  /// No description provided for @notificationSound.
  ///
  /// In ar, this message translates to:
  /// **'صوت الإشعار'**
  String get notificationSound;

  /// No description provided for @biometricAuth.
  ///
  /// In ar, this message translates to:
  /// **'المصادقة البيومترية'**
  String get biometricAuth;

  /// No description provided for @biometricAuthSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'استخدم بصمة الإصبع أو Face ID للدخول'**
  String get biometricAuthSubtitle;

  /// No description provided for @appVersion.
  ///
  /// In ar, this message translates to:
  /// **'إصدار التطبيق'**
  String get appVersion;

  /// No description provided for @aboutApp.
  ///
  /// In ar, this message translates to:
  /// **'عن التطبيق'**
  String get aboutApp;

  /// No description provided for @support.
  ///
  /// In ar, this message translates to:
  /// **'الدعم الفني'**
  String get support;

  /// No description provided for @forceUpdateTitle.
  ///
  /// In ar, this message translates to:
  /// **'تحديث مطلوب'**
  String get forceUpdateTitle;

  /// No description provided for @forceUpdateMessage.
  ///
  /// In ar, this message translates to:
  /// **'يوجد تحديث جديد للتطبيق. يرجى التحديث للاستمرار.'**
  String get forceUpdateMessage;

  /// No description provided for @optionalUpdateTitle.
  ///
  /// In ar, this message translates to:
  /// **'تحديث متاح'**
  String get optionalUpdateTitle;

  /// No description provided for @optionalUpdateMessage.
  ///
  /// In ar, this message translates to:
  /// **'يوجد إصدار جديد من التطبيق. هل تريد التحديث الآن؟'**
  String get optionalUpdateMessage;

  /// No description provided for @updateNow.
  ///
  /// In ar, this message translates to:
  /// **'تحديث الآن'**
  String get updateNow;

  /// No description provided for @updateLater.
  ///
  /// In ar, this message translates to:
  /// **'لاحقاً'**
  String get updateLater;

  /// No description provided for @biometricReason.
  ///
  /// In ar, this message translates to:
  /// **'يرجى التحقق من هويتك للوصول للتطبيق'**
  String get biometricReason;

  /// No description provided for @biometricFailed.
  ///
  /// In ar, this message translates to:
  /// **'فشل التحقق البيومتري'**
  String get biometricFailed;

  /// No description provided for @offlineMode.
  ///
  /// In ar, this message translates to:
  /// **'وضع عدم الاتصال'**
  String get offlineMode;

  /// No description provided for @offlineModeMessage.
  ///
  /// In ar, this message translates to:
  /// **'التطبيق يعمل بآخر بيانات محفوظة'**
  String get offlineModeMessage;

  /// No description provided for @syncNow.
  ///
  /// In ar, this message translates to:
  /// **'مزامنة الآن'**
  String get syncNow;

  /// No description provided for @attachmentCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} مرفق'**
  String attachmentCount(int count);

  /// No description provided for @commentCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} تعليق'**
  String commentCount(int count);

  /// No description provided for @openExternal.
  ///
  /// In ar, this message translates to:
  /// **'فتح بالتطبيق الخارجي'**
  String get openExternal;

  /// No description provided for @downloadFile.
  ///
  /// In ar, this message translates to:
  /// **'تحميل'**
  String get downloadFile;

  /// No description provided for @shareFile.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة'**
  String get shareFile;

  /// No description provided for @imageCount.
  ///
  /// In ar, this message translates to:
  /// **'{current} / {total}'**
  String imageCount(int current, int total);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
