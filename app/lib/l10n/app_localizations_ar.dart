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
  String get roleAdmin => 'مدير';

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
}
