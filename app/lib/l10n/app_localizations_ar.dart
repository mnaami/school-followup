// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'متابعة الحفظ';

  @override
  String get appTagline => 'لحلقات تحفيظ القرآن';

  @override
  String get loading => 'جارٍ التحميل';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get cancel => 'إلغاء';

  @override
  String get save => 'حفظ';

  @override
  String get loginTitle => 'تسجيل الدخول';

  @override
  String get registerTitle => 'إنشاء حساب';

  @override
  String get forgotTitle => 'نسيت كلمة المرور';

  @override
  String get resetPasswordTitle => 'إعادة تعيين كلمة المرور';

  @override
  String get verifyEmailTitle => 'تأكيد البريد الإلكتروني';

  @override
  String get invitationTitle => 'دعوة';

  @override
  String get institutionsTitle => 'المؤسسات';

  @override
  String get classesTitle => 'الحلقات';

  @override
  String get classTitle => 'الحلقة';

  @override
  String get recordTitle => 'تسجيل الحصة';

  @override
  String get overviewTitle => 'نظرة عامة';

  @override
  String get studentTitle => 'الطالب';

  @override
  String get membersTitle => 'الأعضاء';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get emailLabel => 'البريد الإلكتروني';

  @override
  String get passwordLabel => 'كلمة المرور';

  @override
  String get displayNameLabel => 'الاسم';

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String get loginAction => 'دخول';

  @override
  String get registerAction => 'إنشاء الحساب';

  @override
  String get noAccountPrompt => 'ليس لديك حساب؟';

  @override
  String get haveAccountPrompt => 'لديك حساب؟';

  @override
  String get forgotLink => 'نسيت كلمة المرور؟';

  @override
  String get signInWithGoogle => 'المتابعة باستخدام Google';

  @override
  String get googleFailed => 'تعذّر تسجيل الدخول عبر Google';

  @override
  String get orDivider => 'أو';

  @override
  String get requiredField => 'هذا الحقل مطلوب';

  @override
  String get invalidValue => 'قيمة غير صالحة';

  @override
  String get invalidEmail => 'بريد إلكتروني غير صالح';

  @override
  String get passwordTooShort => 'كلمة المرور يجب ألا تقل عن ٨ أحرف';

  @override
  String get passwordTooLong => 'كلمة المرور طويلة جدًا';

  @override
  String get invalidCredentials => 'بيانات الدخول غير صحيحة';

  @override
  String get emailAlreadyRegistered => 'هذا البريد الإلكتروني مسجّل مسبقًا';

  @override
  String get networkError =>
      'تعذّر الاتصال بالخادم. تحقق من اتصالك بالإنترنت وحاول مجددًا.';

  @override
  String get genericError => 'حدث خطأ غير متوقع. حاول مجددًا.';

  @override
  String get forgotIntro =>
      'أدخل بريدك الإلكتروني وسنرسل إليك رابطًا لإعادة تعيين كلمة المرور.';

  @override
  String get forgotSend => 'إرسال الرابط';

  @override
  String get forgotSent =>
      'إن كان هذا البريد مسجّلًا لدينا فقد أرسلنا إليه رابط إعادة تعيين كلمة المرور.';

  @override
  String get backToLogin => 'العودة إلى تسجيل الدخول';

  @override
  String get newPasswordLabel => 'كلمة المرور الجديدة';

  @override
  String get resetAction => 'تعيين كلمة المرور';

  @override
  String get resetDone => 'تم تغيير كلمة المرور. يمكنك تسجيل الدخول الآن.';

  @override
  String get resetInvalidToken => 'رابط إعادة التعيين غير صالح أو منتهي';

  @override
  String get verifyInProgress => 'جارٍ تأكيد بريدك الإلكتروني…';

  @override
  String get verifyDone => 'تم تأكيد بريدك الإلكتروني';

  @override
  String get verifyFailed => 'تعذّر تأكيد البريد: الرابط غير صالح أو منتهي';

  @override
  String get continueAction => 'متابعة';

  @override
  String get invitationInvalid => 'الدعوة غير صالحة أو منتهية';

  @override
  String invitationFor(String institution) {
    return 'دعوة للانضمام إلى $institution';
  }

  @override
  String invitationRoleLine(String role) {
    return 'الدور: $role';
  }

  @override
  String invitationEmailLine(String email) {
    return 'الدعوة مرسلة إلى $email';
  }

  @override
  String get roleAdmin => 'مشرف';

  @override
  String get roleTeacher => 'معلّم';

  @override
  String get invitationSignIn => 'تسجيل الدخول للقبول';

  @override
  String get invitationRegister => 'إنشاء حساب للقبول';

  @override
  String get invitationAccept => 'قبول الدعوة';

  @override
  String get invitationEmailMismatch =>
      'هذه الدعوة مرسلة إلى بريد إلكتروني آخر. سجّل الدخول بالبريد الذي وصلته عليه الدعوة.';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get menuTooltip => 'القائمة';

  @override
  String get switchInstitution => 'تبديل المؤسسة';

  @override
  String get offlineTitle => 'لا يوجد اتصال';

  @override
  String get offlineBody =>
      'لا يوجد اتصال — نعيد المحاولة تلقائيًا عند عودة الشبكة. ما سُجّل على هذا الجهاز محفوظ.';

  @override
  String get tooManyRequests => 'محاولات كثيرة، حاول مرة أخرى بعد قليل';

  @override
  String get offlineRetry => 'إعادة المحاولة الآن';

  @override
  String get institutionsEmpty =>
      'لا تنتمي إلى أي مؤسسة بعد. أنشئ مؤسسة جديدة أو اطلب دعوة من المشرف.';

  @override
  String get createInstitution => 'إنشاء مؤسسة';

  @override
  String get createInstitutionTitle => 'مؤسسة جديدة';

  @override
  String get institutionSettings => 'إعدادات المؤسسة';

  @override
  String get institutionMembers => 'الأعضاء والدعوات';

  @override
  String get institutionNameLabel => 'اسم المؤسسة';

  @override
  String get institutionKindLabel => 'نوع المؤسسة';

  @override
  String get kindMosque => 'مسجد';

  @override
  String get kindSchool => 'مدرسة';

  @override
  String get kindOther => 'أخرى';

  @override
  String get cityLabel => 'المدينة (اختياري)';

  @override
  String get defaultRiwayaLabel => 'الرواية الافتراضية';

  @override
  String get riwayaWarsh => 'ورش';

  @override
  String get riwayaHafs => 'حفص';

  @override
  String get revisionIntervalLabel => 'مدة المراجعة (بالأيام)';

  @override
  String get revisionIntervalInvalid => 'أدخل عددًا صحيحًا بين ١ و٣٦٥';

  @override
  String get nameTooLong => 'الاسم طويل جدًا (٢٠٠ حرف كحد أقصى)';

  @override
  String get settingsSaved => 'تم حفظ الإعدادات';

  @override
  String get notAllowed => 'ليست لديك صلاحية لعرض هذه الصفحة';

  @override
  String get forbiddenError => 'ليست لديك صلاحية لتنفيذ هذا الإجراء';

  @override
  String get errLastAdmin => 'يجب أن تحتفظ المؤسسة بمشرف نشط واحد على الأقل';

  @override
  String get errRiwayaLockEntries =>
      'لا يمكن تغيير الرواية الافتراضية لأن لدى طلاب يستخدمونها سجلات حفظ';

  @override
  String get errRiwayaLockTarget =>
      'لا يمكن تغيير الرواية الافتراضية لأن لدى طلاب يستخدمونها مدى مستهدفًا';

  @override
  String get errAlreadyMember => 'هذا الشخص عضو في المؤسسة بهذا الدور بالفعل';

  @override
  String get membersSection => 'الأعضاء';

  @override
  String get membersEmpty => 'لا يوجد أعضاء';

  @override
  String get statusActive => 'نشط';

  @override
  String get statusDisabled => 'معطّل';

  @override
  String get memberEditTitle => 'تعديل العضو';

  @override
  String get memberRolesLabel => 'الأدوار';

  @override
  String get memberActiveLabel => 'العضو نشط';

  @override
  String get memberNeedsRole => 'اختر دورًا واحدًا على الأقل';

  @override
  String get invitationsSection => 'الدعوات المعلّقة';

  @override
  String get invitationsEmpty => 'لا توجد دعوات معلّقة';

  @override
  String get inviteTitle => 'دعوة عضو جديد';

  @override
  String get inviteRoleLabel => 'الدور';

  @override
  String get inviteSend => 'إرسال الدعوة';

  @override
  String get inviteSent => 'تم إرسال الدعوة';

  @override
  String get revokeInvitation => 'إلغاء الدعوة';

  @override
  String get revokeConfirmTitle => 'إلغاء الدعوة؟';

  @override
  String revokeConfirmBody(String email) {
    return 'سيتم إلغاء الدعوة المرسلة إلى $email.';
  }

  @override
  String get revokeConfirmYes => 'نعم، ألغِ الدعوة';

  @override
  String get revokeConfirmNo => 'تراجع';

  @override
  String get rangePickerTitle => 'تحديد المقطع';

  @override
  String get rangeTabUnits => 'بالوحدات';

  @override
  String get rangeTabCustom => 'مخصّص';

  @override
  String get rangeStartLabel => 'البداية';

  @override
  String get rangeEndLabel => 'النهاية';

  @override
  String get rangeExtendStart => 'تمديد البداية بوحدة';

  @override
  String get rangeShrinkStart => 'تقليص البداية بوحدة';

  @override
  String get rangeExtendEnd => 'تمديد النهاية بوحدة';

  @override
  String get rangeShrinkEnd => 'تقليص النهاية بوحدة';

  @override
  String get rangeConfirm => 'تأكيد';

  @override
  String get surahLabel => 'السورة';

  @override
  String get ayahLabel => 'الآية';

  @override
  String get ayahInvalid => 'رقم الآية غير صحيح';

  @override
  String get quranLoadFailed =>
      'تعذّر تحميل بيانات القرآن. تحقق من الاتصال ثم أعد المحاولة.';

  @override
  String get classesEmpty => 'لا حلقات بعد';

  @override
  String get newClass => 'حلقة جديدة';

  @override
  String get renameClass => 'تعديل اسم الحلقة';

  @override
  String get assignTeachers => 'تعيين المعلّمين';

  @override
  String get archiveClass => 'أرشفة الحلقة';

  @override
  String get classNameLabel => 'اسم الحلقة';

  @override
  String classStudentCount(int count) {
    return 'عدد الطلاب: $count';
  }

  @override
  String get recordAction => 'تسجيل حصة';

  @override
  String get overviewAction => 'نظرة عامة';

  @override
  String get archiveClassTitle => 'أرشفة الحلقة؟';

  @override
  String archiveClassBody(String name) {
    return 'سيتم إخفاء الحلقة «$name» من القائمة.';
  }

  @override
  String get archiveClassYes => 'نعم، أرشِف';

  @override
  String get teachersTitle => 'معلّمو الحلقة';

  @override
  String get noTeachers => 'لا يوجد معلّمون نشطون في المؤسسة';

  @override
  String get errClassHasStudents =>
      'لا يمكن أرشفة حلقة ما زال فيها طلاب. انقل الطلاب أولًا.';

  @override
  String get errClassArchived => 'هذه الحلقة مؤرشفة';

  @override
  String get errClassNameTaken => 'توجد حلقة بهذا الاسم بالفعل';

  @override
  String get errNotTeacher => 'هذا المستخدم ليس معلّمًا في المؤسسة';

  @override
  String get studentsEmpty => 'لا يوجد طلاب في هذه الحلقة';

  @override
  String get newStudent => 'طالب جديد';

  @override
  String get editStudent => 'تعديل بيانات الطالب';

  @override
  String get moveStudent => 'نقل إلى حلقة أخرى';

  @override
  String get deactivateStudent => 'إيقاف الطالب';

  @override
  String get setBaseline => 'نقطة البداية';

  @override
  String get deactivateTitle => 'إيقاف الطالب؟';

  @override
  String deactivateBody(String name) {
    return 'سيتم إيقاف الطالب «$name». تبقى سجلاته محفوظة.';
  }

  @override
  String get deactivateYes => 'نعم، أوقِف';

  @override
  String get errAlreadyInClass => 'الطالب موجود في هذه الحلقة بالفعل';

  @override
  String get errFutureDate => 'لا يجوز اختيار تاريخ في المستقبل';

  @override
  String get errBeforeEnrollment =>
      'التاريخ سابق لبداية التسجيل الحالي في الحلقة';

  @override
  String get errStudentInactive => 'الطالب موقوف';

  @override
  String get errRiwayaLockedEntries =>
      'لا يمكن تغيير الرواية بعد تسجيل حفظ لهذا الطالب';

  @override
  String get errInvalidTarget => 'المدى المستهدف غير صالح';

  @override
  String get errBaselineForbidden =>
      'لا يمكنك تعديل نقطة البداية إلا إذا كنت مشرفًا أو معلّم حلقة الطالب';

  @override
  String get studentNewTitle => 'طالب جديد';

  @override
  String get studentEditTitle => 'تعديل الطالب';

  @override
  String get firstNameLabel => 'الاسم';

  @override
  String get lastNameLabel => 'اللقب';

  @override
  String get genderLabel => 'الجنس';

  @override
  String get genderMale => 'ذكر';

  @override
  String get genderFemale => 'أنثى';

  @override
  String get birthDateLabel => 'تاريخ الميلاد (اختياري)';

  @override
  String get clearField => 'مسح';

  @override
  String get riwayaLabel => 'الرواية';

  @override
  String riwayaInstitutionDefault(String riwaya) {
    return 'حسب المؤسسة ($riwaya)';
  }

  @override
  String get directionLabel => 'اتجاه الحفظ';

  @override
  String get directionBackward => 'من الناس إلى الفاتحة';

  @override
  String get directionForward => 'من الفاتحة إلى الناس';

  @override
  String get trackingUnitLabel => 'وحدة المتابعة';

  @override
  String get unitSurah => 'سورة';

  @override
  String get unitJuz => 'جزء';

  @override
  String get unitHizb => 'حزب';

  @override
  String get unitThumn => 'ثمن';

  @override
  String get unitRub => 'ربع';

  @override
  String get unitCustom => 'مخصص';

  @override
  String get targetRangeLabel => 'المدى المستهدف (اختياري)';

  @override
  String get targetRangeNone => 'بدون مدى مستهدف';

  @override
  String get targetRangePick => 'تحديد المدى';

  @override
  String get moveTitle => 'نقل الطالب';

  @override
  String get moveClassLabel => 'الحلقة الجديدة';

  @override
  String get moveDateLabel => 'تاريخ النقل';

  @override
  String get moveNoClasses => 'لا توجد حلقات أخرى متاحة';

  @override
  String get moveConfirm => 'نقل';

  @override
  String get baselineTitle => 'نقطة البداية';

  @override
  String get baselineReplaceNote =>
      'الحفظ يستبدل نقطة البداية السابقة بالكامل.';

  @override
  String get baselineAddRange => 'إضافة مقطع';

  @override
  String get baselineDateLabel => 'تاريخ نقطة البداية';

  @override
  String get baselineEmpty => 'لم تُضف أي مقاطع بعد';

  @override
  String get removeRange => 'حذف المقطع';

  @override
  String get clearBaseline => 'مسح نقطة البداية';

  @override
  String get clearBaselineTitle => 'مسح نقطة البداية؟';

  @override
  String get clearBaselineBody =>
      'سيتم حذف نقطة البداية المسجلة لهذا الطالب ولا يمكن التراجع عن ذلك.';

  @override
  String get clearBaselineYes => 'نعم، امسح';

  @override
  String get outboxBadgeTooltip => 'حصص بانتظار الإرسال';

  @override
  String get outboxBadgeFailedTooltip => 'تعذّر إرسال بعض الحصص';

  @override
  String get outboxSheetTitle => 'الحصص غير المرسلة';

  @override
  String get outboxPendingSection => 'بانتظار الإرسال';

  @override
  String get outboxFailedSection => 'تعذّر إرسالها';

  @override
  String get outboxSending => 'جارٍ الإرسال…';

  @override
  String get outboxWaiting => 'ستُرسل تلقائيًا عند توفّر الاتصال';

  @override
  String get outboxEmpty => 'كل الحصص أُرسلت.';

  @override
  String outboxUntitled(String time) {
    return 'حصة محفوظة في $time';
  }

  @override
  String get outboxDiscard => 'حذف';

  @override
  String get outboxDiscardTitle => 'حذف الحصة غير المرسلة؟';

  @override
  String get outboxDiscardBody =>
      'لم تصل هذه الحصة إلى الخادم، وسيضيع ما سُجّل فيها نهائيًا.';

  @override
  String get outboxDiscardYes => 'نعم، احذف';

  @override
  String get outboxErrorGone =>
      'حذف المسؤول هذه الحصة من الخادم، فلم تُحفظ التعديلات.';

  @override
  String get outboxErrorInvalid =>
      'رفض الخادم بيانات هذه الحصة لأنها غير صالحة.';

  @override
  String get outboxErrorForbidden => 'ليست لديك صلاحية تسجيل هذه الحصة.';

  @override
  String get outboxErrorNotFound =>
      'لم تعد الحلقة أو أحد الطلاب موجودًا على الخادم.';

  @override
  String get outboxErrorConflict =>
      'تتعارض هذه الحصة مع بيانات محفوظة على الخادم.';

  @override
  String outboxUnreadable(int count) {
    return 'تعذّرت قراءة بعض الحصص المحفوظة على هذا الجهاز (عددها $count)، فلن تُرسل. بقيت محفوظة ولم تُحذف.';
  }

  @override
  String get outboxReadFailed =>
      'تعذّرت قراءة الحصص المحفوظة على هذا الجهاز، فقد توجد حصص لم تُرسل.';

  @override
  String get logoutUnsentTitle => 'حصص لم تُرسل بعد';

  @override
  String logoutUnsentBody(int count) {
    return 'لديك حصص لم تُرسل بعد إلى الخادم (عددها $count). إذا خرجت ستبقى محفوظة على هذا الجهاز، ولن تُرسل إلا عندما تدخل بحسابك مرة أخرى على هذا الجهاز.';
  }

  @override
  String get logoutUnknownTitle => 'تعذّر التحقق من الحصص غير المرسلة';

  @override
  String get logoutUnknownBody =>
      'لم نستطع معرفة إن كانت لديك حصص لم تُرسل بعد إلى الخادم. إذا خرجت فقد تبقى حصص على هذا الجهاز ولن تُرسل إلا عندما تدخل بحسابك مرة أخرى عليه.';

  @override
  String get logoutAnyway => 'الخروج على أي حال';

  @override
  String get recordNew => 'حفظ جديد';

  @override
  String get recordRevision => 'مراجعة';

  @override
  String get recordAddRevision => 'مراجعة';

  @override
  String recordAddRevisionFor(String name) {
    return 'إضافة مراجعة لـ $name';
  }

  @override
  String get recordRemoveRevision => 'حذف المراجعة';

  @override
  String get recordNoRange => '—';

  @override
  String recordPickRangeFor(String kind, String name) {
    return 'اختيار مقطع $kind لـ $name';
  }

  @override
  String get attendancePresent => 'حاضر';

  @override
  String get attendanceAbsent => 'غائب';

  @override
  String get attendanceLate => 'متأخر';

  @override
  String get attendanceExcused => 'معذور';

  @override
  String recordAttendanceFor(String name, String state) {
    return 'حضور $name: $state. انقر للتغيير';
  }

  @override
  String recordRatingFor(String level, String name) {
    return '$level لـ $name';
  }

  @override
  String recordRevisionRatingFor(String level, String name) {
    return '$level لمراجعة $name';
  }

  @override
  String get recordNote => 'ملاحظة';

  @override
  String recordNoteFor(String name) {
    return 'ملاحظة عن $name';
  }

  @override
  String recordNotesTitle(String name) {
    return 'ملاحظات عن $name';
  }

  @override
  String get recordMistakesNote => 'الأخطاء (سيراها الولي لاحقًا)';

  @override
  String recordMistakesFor(String kind, String name) {
    return 'أخطاء $kind — $name';
  }

  @override
  String get recordTeacherNote => 'ملاحظة المعلّم (سيراها الولي)';

  @override
  String get recordPrivateNote => 'ملاحظة خاصة (للمشرفين والمعلّمين فقط)';

  @override
  String get recordSessionNote => 'ملاحظة الحصة';

  @override
  String get recordSessionNoteHint => 'ملاحظة عامة عن الحصة كلها';

  @override
  String get recordSaved => 'تم الحفظ — سيُرسل تلقائيًا';

  @override
  String get recordSaveFailed =>
      'تعذّر الحفظ على هذا الجهاز، فلم تُحفظ الحصة. حاول مجددًا.';

  @override
  String get recordSaveSignedOut =>
      'انتهت جلستك، فلم تُحفظ الحصة. سجّل الدخول ثم احفظ مجددًا.';

  @override
  String get recordExistingBanner => 'يوجد تسجيل سابق لهذا اليوم';

  @override
  String get recordOpenExisting => 'فتح';

  @override
  String get recordOpenFailed => 'تعذّر فتح التسجيل السابق. حاول مجددًا.';

  @override
  String get recordUnsavedTitle => 'تغييرات غير محفوظة';

  @override
  String get recordUnsavedBody =>
      'لم تحفظ تعديلاتك على هذه الحصة. هل تريد تركها؟';

  @override
  String get recordUnsavedDiscard => 'ترك التعديلات';

  @override
  String get recordUnsavedStay => 'متابعة التسجيل';

  @override
  String get recordForbidden =>
      'لا يمكنك تسجيل حصص هذه الحلقة إلا إذا كنت مشرفًا أو معلّمًا لها.';

  @override
  String get recordNoStudents => 'لا يوجد طلاب في هذه الحلقة في هذا التاريخ.';

  @override
  String get recordSubject => 'المادة';

  @override
  String get recordDate => 'التاريخ';

  @override
  String recordHeader(String className, String subject, String date) {
    return '$className • $subject • $date';
  }

  @override
  String get recordStructureUnavailable =>
      'تعذّر تحميل بيانات المصحف لهذه الرواية، فلا يمكن تغيير المقطع الآن. تحقق من الاتصال وحاول لاحقًا.';

  @override
  String recordDroppedStudents(int count) {
    return 'تمت إزالة $count من التلاميذ الذين لم يعودوا في هذه الحلقة';
  }

  @override
  String get progressPercentLabel => 'نسبة الحفظ';

  @override
  String get progressTargetLabel => 'الهدف';

  @override
  String get progressReached => 'وصل إلى';

  @override
  String get progressNext => 'التالي';

  @override
  String get progressNothingYet => 'لا شيء بعد';

  @override
  String get hizbMapTitle => 'خريطة الأحزاب';

  @override
  String hizbCellLabel(int n) {
    return 'الحزب $n';
  }

  @override
  String percentValue(String value) {
    return '$value٪';
  }

  @override
  String hizbCellSemantics(String cell, String percent) {
    return '$cell، $percent';
  }

  @override
  String hizbCellSemanticsRevision(String cell, String percent, String note) {
    return '$cell، $percent، $note';
  }

  @override
  String hizbInfo(int n, String percent) {
    return 'الحزب $n — نسبة الحفظ $percent';
  }

  @override
  String get hizbNeedsRevisionNote => 'يحتاج مراجعة';

  @override
  String get legendMemorized => 'محفوظ';

  @override
  String get legendPartial => 'محفوظ جزئيًا';

  @override
  String get legendNone => 'لم يُحفظ';

  @override
  String get legendRevision => 'يحتاج مراجعة';

  @override
  String get revisionTitle => 'للمراجعة';

  @override
  String get revisionEmpty => 'لا توجد مقاطع تحتاج مراجعة';

  @override
  String revisionSince(String date) {
    return 'منذ $date';
  }

  @override
  String get weakMarker => 'ضعيف';

  @override
  String get historyTitle => 'السجل';

  @override
  String get historyEmpty => 'لا يوجد سجل بعد';

  @override
  String get historyShowMore => 'عرض المزيد';

  @override
  String get kindNew => 'حفظ جديد';

  @override
  String get kindRevision => 'مراجعة';

  @override
  String get kindBaseline => 'نقطة البداية';

  @override
  String noteMistakes(String note) {
    return 'الأخطاء: $note';
  }

  @override
  String noteTeacher(String note) {
    return 'ملاحظة: $note';
  }

  @override
  String notePrivate(String note) {
    return 'ملاحظة خاصة: $note';
  }

  @override
  String get staffOnly => 'للمعلّمين فقط';

  @override
  String overviewStreakPresent(int n) {
    return 'حضور متتالٍ: $n';
  }

  @override
  String overviewStreakAbsent(int n) {
    return 'غياب متتالٍ: $n';
  }

  @override
  String overviewRevisionCount(int n) {
    return 'مراجعة: $n';
  }

  @override
  String get overviewNoResult => 'لا توجد نتيجة بعد';

  @override
  String get parentsTitle => 'أولياء الأمور';

  @override
  String get parentsEmpty => 'لا يوجد أولياء أمور مرتبطون';

  @override
  String get parentAddTitle => 'إضافة ولي أمر';

  @override
  String get parentAddSubmit => 'إضافة';

  @override
  String get parentPending => 'دعوة بانتظار القبول';

  @override
  String parentExpires(String date) {
    return 'تنتهي في $date';
  }

  @override
  String get parentLinked => 'تم ربط ولي الأمر';

  @override
  String parentInvited(String email) {
    return 'أُرسلت دعوة إلى $email';
  }

  @override
  String get parentRemoveTitle => 'إزالة ولي الأمر';

  @override
  String parentRemoveBody(String name) {
    return 'إزالة $name؟ لن يرى بيانات الطالب بعد الآن';
  }

  @override
  String get parentRemoveYes => 'إزالة';

  @override
  String get relationLabel => 'صلة القرابة';

  @override
  String get relationRequired => 'اختر صلة القرابة';

  @override
  String get relationFather => 'أب';

  @override
  String get relationMother => 'أم';

  @override
  String get relationGuardian => 'ولي';

  @override
  String get childrenTitle => 'أبنائي';

  @override
  String get childrenEmpty => 'لا يوجد أبناء مرتبطون بحسابك بعد';

  @override
  String get myInstitutions => 'مؤسساتي';

  @override
  String childPlace(String institution, String className) {
    return '$institution · $className';
  }

  @override
  String childReachedLine(String reached) {
    return 'وصل إلى: $reached';
  }

  @override
  String get childUnlinked => 'لم يعد بإمكانك عرض هذا الطالب';

  @override
  String get backToChildren => 'العودة إلى أبنائي';

  @override
  String invitationParentFor(String institution) {
    return 'دعوة لمتابعة أبنائك في $institution';
  }

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get notificationsMarkAllRead => 'تحديد الكل كمقروء';

  @override
  String get notificationsEmpty => 'لا إشعارات بعد';

  @override
  String get notificationsBadgeCapped => '99+';

  @override
  String notificationsBellLabel(int n) {
    return 'الإشعارات، $n غير مقروءة';
  }

  @override
  String get dateToday => 'اليوم';

  @override
  String get dateYesterday => 'أمس';

  @override
  String get weekdayMonday => 'الاثنين';

  @override
  String get weekdayTuesday => 'الثلاثاء';

  @override
  String get weekdayWednesday => 'الأربعاء';

  @override
  String get weekdayThursday => 'الخميس';

  @override
  String get weekdayFriday => 'الجمعة';

  @override
  String get weekdaySaturday => 'السبت';

  @override
  String get weekdaySunday => 'الأحد';

  @override
  String countOf(int done, int total) {
    return '$done من $total';
  }

  @override
  String hizbOfTotal(String count, int total) {
    return '$count من $total حزبًا';
  }

  @override
  String get noValue => '—';

  @override
  String get seeAll => 'عرض الكل';

  @override
  String get monthJanuary => 'يناير';

  @override
  String get monthFebruary => 'فبراير';

  @override
  String get monthMarch => 'مارس';

  @override
  String get monthApril => 'أبريل';

  @override
  String get monthMay => 'مايو';

  @override
  String get monthJune => 'يونيو';

  @override
  String get monthJuly => 'يوليو';

  @override
  String get monthAugust => 'أغسطس';

  @override
  String get monthSeptember => 'سبتمبر';

  @override
  String get monthOctober => 'أكتوبر';

  @override
  String get monthNovember => 'نوفمبر';

  @override
  String get monthDecember => 'ديسمبر';

  @override
  String homeDayLine(String weekday, int day, String month) {
    return '$weekday $day $month';
  }

  @override
  String get homeActionFollowUp => 'المتابعة';

  @override
  String kpiDeltaUp(String value) {
    return 'ارتفاع $value';
  }

  @override
  String kpiDeltaDown(String value) {
    return 'انخفاض $value';
  }

  @override
  String get homeKpiRecordedToday => 'حصص مسجّلة اليوم';

  @override
  String get homeKpiAttendance7d => 'الحضور (7 أيام)';

  @override
  String get homeKpiNewHizbMonth => 'أحزاب جديدة (الشهر)';

  @override
  String get homeFollowUp => 'يحتاجون متابعة';

  @override
  String get homeMyClasses => 'حلقاتي';

  @override
  String homeClassStudents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count طالب',
      many: '$count طالبًا',
      few: '$count طلاب',
      two: 'طالبان',
      one: 'طالب واحد',
      zero: 'لا طلاب',
    );
    return '$_temp0';
  }

  @override
  String homeClassLine(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count طالب',
      many: '$count طالبًا',
      few: '$count طلاب',
      two: 'طالبان',
      one: 'طالب واحد',
      zero: 'لا طلاب',
    );
    return '$_temp0 · آخر حصة $date';
  }

  @override
  String get homeRecordedToday => 'تمّ اليوم';

  @override
  String get homeNoSessionsYet => 'لا حصص بعد';

  @override
  String get homeNotRecordedToday => 'لم تُسجَّل اليوم';

  @override
  String get followUpAbsentTwice => 'غائب آخر حصتين';

  @override
  String get followUpWeakRevision => 'مراجعة ضعيفة تحتاج إعادة';

  @override
  String get followUpNoNewMemorization => 'لا حفظ جديد منذ 14 يومًا';

  @override
  String get followUpPillAbsent => 'غياب';

  @override
  String get followUpPillRevision => 'مراجعة';

  @override
  String get followUpPillMemorization => 'حفظ';

  @override
  String get followUpEmpty => 'لا أحد يحتاج متابعة الآن';

  @override
  String get teacherNoClasses => 'لا حلقات مسندة إليك بعد';

  @override
  String get teacherNoClassesHint =>
      'عندما يسند إليك مدير المؤسسة حلقة ستظهر هنا.';

  @override
  String adminRoleLine(String institution) {
    return '$institution · مدير';
  }

  @override
  String get adminOverviewTitle => 'نظرة عامة';

  @override
  String get adminKpiStudents => 'الطلاب';

  @override
  String get adminKpiClasses => 'الحلقات';

  @override
  String get adminKpiSessionsWeek => 'حصص هذا الأسبوع';

  @override
  String get adminClassesSection => 'الحلقات';

  @override
  String get adminManage => 'إدارة';

  @override
  String adminStaleDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'لا حصص منذ $n يوم',
      many: 'لا حصص منذ $n يومًا',
      few: 'لا حصص منذ $n أيام',
      two: 'لا حصص منذ يومين',
      one: 'لا حصص منذ يوم',
      zero: 'لا حصص اليوم',
    );
    return '$_temp0';
  }

  @override
  String get adminPendingTitle => 'دعوات معلّقة';

  @override
  String adminPendingRow(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n دعوة لم تُقبل بعد',
      many: '$n دعوة لم تُقبل بعد',
      few: '$n دعوات لم تُقبل بعد',
      two: 'دعوتان لم تُقبلا بعد',
      one: 'دعوة واحدة لم تُقبل بعد',
      zero: 'لا دعوات معلّقة',
    );
    return '$_temp0';
  }

  @override
  String get adminView => 'عرض';

  @override
  String get adminSummaryTitle => 'ملخص المؤسسة';

  @override
  String adminSummaryStale(int n) {
    return 'حلقات بلا حصص حديثة: $n';
  }

  @override
  String adminSummaryPending(int n) {
    return 'دعوات لم تُقبل بعد: $n';
  }

  @override
  String get parentRoleLine => 'ولي الأمر';

  @override
  String get parentHomeTitle => 'أبناؤكم';

  @override
  String get parentMemorized => 'الحفظ';

  @override
  String get parentLastSession => 'آخر حصة';

  @override
  String get parentLastNew => 'آخر حفظ';

  @override
  String get parentAttendance => 'الحضور';

  @override
  String get parentLatestNotifications => 'آخر الإشعارات';

  @override
  String get noChildrenTitle => 'لا يوجد أبناء مرتبطون بحسابك';

  @override
  String get noChildrenHint => 'يربط المعلّم حسابك بأبنائك، فيظهرون هنا.';

  @override
  String get recordSessionFab => 'تسجيل حصة';

  @override
  String get recordPickClass => 'اختر الحلقة';

  @override
  String get followUpOther => 'يحتاج متابعة';

  @override
  String get followUpPillOther => 'متابعة';

  @override
  String childCardPlace(String institution, String className, String riwaya) {
    return '$institution · $className · $riwaya';
  }

  @override
  String childCardPlaceNoClass(String institution, String riwaya) {
    return '$institution · $riwaya';
  }

  @override
  String get tabHome => 'الرئيسية';

  @override
  String get tabClasses => 'الحلقات';

  @override
  String get tabMembers => 'الأعضاء';

  @override
  String get tabNotifications => 'الإشعارات';

  @override
  String get tabMore => 'المزيد';

  @override
  String get moreTitle => 'المزيد';

  @override
  String get morePrayerTimesHint => 'الولاية وتصحيح الأوقات';

  @override
  String saveWithCount(int done, int total) {
    return 'حفظ الحصة · $done من $total';
  }

  @override
  String recordSubtitle(String className, String day) {
    return '$className · $day';
  }

  @override
  String recordSuggested(String label) {
    return 'مقترح: $label';
  }

  @override
  String recordFilterAll(int n) {
    return 'الكل $n';
  }

  @override
  String recordFilterPending(int n) {
    return 'لم يُسجَّل $n';
  }

  @override
  String recordFilterAbsent(int n) {
    return 'غائبون $n';
  }

  @override
  String get recordFilterEmpty => 'لا أحد في هذا التصنيف';

  @override
  String get progressTotal => 'الحفظ الكلي';

  @override
  String get recentSessions => 'آخر الحصص';

  @override
  String get classAverageMemorized => 'متوسط الحفظ';

  @override
  String get classAttendance30 => 'الحضور (30 يومًا)';

  @override
  String hizbCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n حزب',
      many: '$n حزبًا',
      few: '$n أحزاب',
      two: 'حزبان',
      one: 'حزب واحد',
      zero: '0 حزب',
    );
    return '$_temp0';
  }

  @override
  String hizbCountDecimal(String count) {
    return '$count حزب';
  }

  @override
  String get classTabStudents => 'الطلاب';

  @override
  String get classTabSessions => 'الحصص';

  @override
  String classSessionLine(String date, String subject) {
    return '$date · $subject';
  }

  @override
  String classSessionPresent(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n حاضر',
      many: '$n حاضرًا',
      few: '$n حاضرين',
      two: 'حاضران',
      one: 'حاضر واحد',
      zero: 'لا حاضرين',
    );
    return '$_temp0';
  }

  @override
  String get classSessionsEmpty => 'لا حصص في آخر 30 يومًا';

  @override
  String get classesEmptyCreate => 'إنشاء حلقة';

  @override
  String get studentsEmptyAdd => 'إضافة طالب';

  @override
  String get languageLabel => 'اللغة';

  @override
  String get languageName => 'العربية';

  @override
  String get themeLabel => 'المظهر';

  @override
  String get themeSystem => 'حسب الهاتف';

  @override
  String get themeDay => 'نهاري';

  @override
  String get themeNight => 'ليلي';

  @override
  String rangeSurah(String name) {
    return 'سورة $name';
  }

  @override
  String rangeJuz(String n) {
    return 'الجزء $n';
  }

  @override
  String rangeHizb(String n) {
    return 'الحزب $n';
  }

  @override
  String rangeThumn(String n) {
    return 'الثمن $n';
  }

  @override
  String rangeRub(String n) {
    return 'الربع $n';
  }

  @override
  String get listSeparator => '، ';

  @override
  String get prayerFajr => 'الفجر';

  @override
  String get prayerDhuhr => 'الظهر';

  @override
  String get prayerAsr => 'العصر';

  @override
  String get prayerMaghrib => 'المغرب';

  @override
  String get prayerIsha => 'العشاء';

  @override
  String slotPrayer(String start) {
    return 'بعد $start';
  }

  @override
  String slotPrayerToPrayer(String start, String end) {
    return 'من بعد $start إلى $end';
  }

  @override
  String slotPrayerToClock(String start, String end) {
    return 'من بعد $start إلى $end';
  }

  @override
  String slotClock(String start) {
    return '$start';
  }

  @override
  String slotClockToClock(String start, String end) {
    return 'من $start إلى $end';
  }

  @override
  String slotClockToPrayer(String start, String end) {
    return 'من $start إلى $end';
  }

  @override
  String slotHoursRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String slotSummaryPrayerHour(String day, String start, String hour) {
    return '$day بعد $start ($hour)';
  }

  @override
  String slotSummaryPrayerHourToPrayer(
    String day,
    String start,
    String hour,
    String end,
  ) {
    return '$day بعد $start ($hour) إلى $end';
  }

  @override
  String slotSummaryPrayerHourToClock(
    String day,
    String start,
    String hour,
    String end,
  ) {
    return '$day بعد $start ($hour) إلى $end';
  }

  @override
  String slotSummaryPrayer(String day, String start) {
    return '$day بعد $start';
  }

  @override
  String slotSummaryPrayerToPrayer(String day, String start, String end) {
    return '$day بعد $start إلى $end';
  }

  @override
  String slotSummaryPrayerToClock(String day, String start, String end) {
    return '$day بعد $start إلى $end';
  }

  @override
  String slotSummaryClock(String day, String start) {
    return '$day $start';
  }

  @override
  String slotSummaryClockToPrayer(String day, String start, String end) {
    return '$day من $start إلى $end';
  }

  @override
  String slotSummaryClockToClock(String day, String start, String end) {
    return '$day من $start إلى $end';
  }

  @override
  String homeSlotMore(String line, String count) {
    return '$line · $count';
  }

  @override
  String parentNextClass(String slot) {
    return 'الحلقة القادمة: $slot';
  }

  @override
  String get homeKpiNoClassesToday => 'لا حلقات اليوم';

  @override
  String get scheduleTitle => 'مواعيد الحلقة';

  @override
  String get scheduleEdit => 'تعديل';

  @override
  String get scheduleNone => 'لم تُحدَّد المواعيد';

  @override
  String get scheduleAdd => 'إضافة';

  @override
  String get scheduleNeedsWilaya => 'حدِّد الولاية لعرض أوقات الصلاة';

  @override
  String get scheduleAddSlot => 'إضافة موعد';

  @override
  String scheduleRemoveSlot(int n) {
    return 'حذف الموعد $n';
  }

  @override
  String get scheduleMax => 'الحد الأقصى 14 موعدًا';

  @override
  String get slotDay => 'يوم الأسبوع';

  @override
  String get slotStart => 'البداية';

  @override
  String get slotEnd => 'النهاية';

  @override
  String get slotNoEnd => 'بدون نهاية';

  @override
  String get slotClearEnd => 'مسح النهاية';

  @override
  String get slotClockChoice => 'ساعة محدَّدة';

  @override
  String get slotErrOrder => 'يجب أن تكون النهاية بعد البداية';

  @override
  String get slotErrDuplicate => 'هذا الموعد مكرَّر';

  @override
  String get scheduleUnsavedBody =>
      'لم تحفظ تعديلاتك على المواعيد. هل تريد تركها؟';

  @override
  String get scheduleUnsavedStay => 'متابعة التعديل';

  @override
  String get prayerSettingsTitle => 'أوقات الصلاة';

  @override
  String get prayerSettingsHint =>
      'تُحسب الأوقات حسب الولاية وتظهر بجانب مواعيد الحلقات.';

  @override
  String get prayerSettingsSaved => 'تم حفظ أوقات الصلاة';

  @override
  String get prayerSettingsSave => 'حفظ أوقات الصلاة';

  @override
  String get wilayaLabel => 'الولاية';

  @override
  String get wilayaNone => 'غير محدَّدة';

  @override
  String get wilayaClear => 'مسح الولاية';

  @override
  String get wilayaSearch => 'ابحث بالاسم أو الرقم';

  @override
  String get wilayaNoMatch => 'لا توجد ولاية مطابقة';

  @override
  String get wilayaCredit => 'بيانات المواقع: © مساهمو OpenStreetMap';

  @override
  String get correctionsTitle => 'تصحيح الأوقات';

  @override
  String get correctionsHint =>
      'قدِّم كل صلاة أو أخِّرها حتى 15 دقيقة لتطابق توقيت المسجد.';

  @override
  String correctionEarlier(String prayer) {
    return 'تقديم $prayer دقيقة واحدة';
  }

  @override
  String correctionLater(String prayer) {
    return 'تأخير $prayer دقيقة واحدة';
  }

  @override
  String correctionMinutes(String value) {
    return '$value د';
  }
}
