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
  String get loading => 'جارٍ التحميل…';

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
  String get classesTitle => 'الأقسام';

  @override
  String get classTitle => 'القسم';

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
}
