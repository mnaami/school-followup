import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';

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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
  static const List<Locale> supportedLocales = <Locale>[Locale('ar')];

  /// Application name shown in the title bar and task switcher
  ///
  /// In ar, this message translates to:
  /// **'متابعة الحفظ'**
  String get appTitle;

  /// No description provided for @loading.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التحميل…'**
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

  /// No description provided for @save.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get save;

  /// No description provided for @loginTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get loginTitle;

  /// No description provided for @registerTitle.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء حساب'**
  String get registerTitle;

  /// No description provided for @forgotTitle.
  ///
  /// In ar, this message translates to:
  /// **'نسيت كلمة المرور'**
  String get forgotTitle;

  /// No description provided for @resetPasswordTitle.
  ///
  /// In ar, this message translates to:
  /// **'إعادة تعيين كلمة المرور'**
  String get resetPasswordTitle;

  /// No description provided for @verifyEmailTitle.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد البريد الإلكتروني'**
  String get verifyEmailTitle;

  /// No description provided for @invitationTitle.
  ///
  /// In ar, this message translates to:
  /// **'دعوة'**
  String get invitationTitle;

  /// No description provided for @institutionsTitle.
  ///
  /// In ar, this message translates to:
  /// **'المؤسسات'**
  String get institutionsTitle;

  /// No description provided for @classesTitle.
  ///
  /// In ar, this message translates to:
  /// **'الأقسام'**
  String get classesTitle;

  /// No description provided for @classTitle.
  ///
  /// In ar, this message translates to:
  /// **'القسم'**
  String get classTitle;

  /// No description provided for @recordTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الحصة'**
  String get recordTitle;

  /// No description provided for @overviewTitle.
  ///
  /// In ar, this message translates to:
  /// **'نظرة عامة'**
  String get overviewTitle;

  /// No description provided for @studentTitle.
  ///
  /// In ar, this message translates to:
  /// **'الطالب'**
  String get studentTitle;

  /// No description provided for @membersTitle.
  ///
  /// In ar, this message translates to:
  /// **'الأعضاء'**
  String get membersTitle;

  /// No description provided for @settingsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get settingsTitle;

  /// No description provided for @emailLabel.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور'**
  String get passwordLabel;

  /// No description provided for @displayNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get displayNameLabel;

  /// No description provided for @showPassword.
  ///
  /// In ar, this message translates to:
  /// **'إظهار كلمة المرور'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء كلمة المرور'**
  String get hidePassword;

  /// No description provided for @loginAction.
  ///
  /// In ar, this message translates to:
  /// **'دخول'**
  String get loginAction;

  /// No description provided for @registerAction.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء الحساب'**
  String get registerAction;

  /// No description provided for @noAccountPrompt.
  ///
  /// In ar, this message translates to:
  /// **'ليس لديك حساب؟'**
  String get noAccountPrompt;

  /// No description provided for @haveAccountPrompt.
  ///
  /// In ar, this message translates to:
  /// **'لديك حساب؟'**
  String get haveAccountPrompt;

  /// No description provided for @forgotLink.
  ///
  /// In ar, this message translates to:
  /// **'نسيت كلمة المرور؟'**
  String get forgotLink;

  /// No description provided for @signInWithGoogle.
  ///
  /// In ar, this message translates to:
  /// **'المتابعة باستخدام Google'**
  String get signInWithGoogle;

  /// No description provided for @googleFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تسجيل الدخول عبر Google'**
  String get googleFailed;

  /// No description provided for @orDivider.
  ///
  /// In ar, this message translates to:
  /// **'أو'**
  String get orDivider;

  /// No description provided for @requiredField.
  ///
  /// In ar, this message translates to:
  /// **'هذا الحقل مطلوب'**
  String get requiredField;

  /// No description provided for @invalidValue.
  ///
  /// In ar, this message translates to:
  /// **'قيمة غير صالحة'**
  String get invalidValue;

  /// No description provided for @invalidEmail.
  ///
  /// In ar, this message translates to:
  /// **'بريد إلكتروني غير صالح'**
  String get invalidEmail;

  /// No description provided for @passwordTooShort.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور يجب ألا تقل عن ٨ أحرف'**
  String get passwordTooShort;

  /// No description provided for @passwordTooLong.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور طويلة جدًا'**
  String get passwordTooLong;

  /// No description provided for @invalidCredentials.
  ///
  /// In ar, this message translates to:
  /// **'بيانات الدخول غير صحيحة'**
  String get invalidCredentials;

  /// No description provided for @emailAlreadyRegistered.
  ///
  /// In ar, this message translates to:
  /// **'هذا البريد الإلكتروني مسجّل مسبقًا'**
  String get emailAlreadyRegistered;

  /// No description provided for @networkError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الاتصال بالخادم. تحقق من اتصالك بالإنترنت وحاول مجددًا.'**
  String get networkError;

  /// No description provided for @genericError.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ غير متوقع. حاول مجددًا.'**
  String get genericError;

  /// No description provided for @forgotIntro.
  ///
  /// In ar, this message translates to:
  /// **'أدخل بريدك الإلكتروني وسنرسل إليك رابطًا لإعادة تعيين كلمة المرور.'**
  String get forgotIntro;

  /// No description provided for @forgotSend.
  ///
  /// In ar, this message translates to:
  /// **'إرسال الرابط'**
  String get forgotSend;

  /// No description provided for @forgotSent.
  ///
  /// In ar, this message translates to:
  /// **'إن كان هذا البريد مسجّلًا لدينا فقد أرسلنا إليه رابط إعادة تعيين كلمة المرور.'**
  String get forgotSent;

  /// No description provided for @backToLogin.
  ///
  /// In ar, this message translates to:
  /// **'العودة إلى تسجيل الدخول'**
  String get backToLogin;

  /// No description provided for @newPasswordLabel.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور الجديدة'**
  String get newPasswordLabel;

  /// No description provided for @resetAction.
  ///
  /// In ar, this message translates to:
  /// **'تعيين كلمة المرور'**
  String get resetAction;

  /// No description provided for @resetDone.
  ///
  /// In ar, this message translates to:
  /// **'تم تغيير كلمة المرور. يمكنك تسجيل الدخول الآن.'**
  String get resetDone;

  /// No description provided for @resetInvalidToken.
  ///
  /// In ar, this message translates to:
  /// **'رابط إعادة التعيين غير صالح أو منتهي'**
  String get resetInvalidToken;

  /// No description provided for @verifyInProgress.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ تأكيد بريدك الإلكتروني…'**
  String get verifyInProgress;

  /// No description provided for @verifyDone.
  ///
  /// In ar, this message translates to:
  /// **'تم تأكيد بريدك الإلكتروني'**
  String get verifyDone;

  /// No description provided for @verifyFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تأكيد البريد: الرابط غير صالح أو منتهي'**
  String get verifyFailed;

  /// No description provided for @continueAction.
  ///
  /// In ar, this message translates to:
  /// **'متابعة'**
  String get continueAction;

  /// No description provided for @invitationInvalid.
  ///
  /// In ar, this message translates to:
  /// **'الدعوة غير صالحة أو منتهية'**
  String get invitationInvalid;

  /// No description provided for @invitationFor.
  ///
  /// In ar, this message translates to:
  /// **'دعوة للانضمام إلى {institution}'**
  String invitationFor(String institution);

  /// No description provided for @invitationRoleLine.
  ///
  /// In ar, this message translates to:
  /// **'الدور: {role}'**
  String invitationRoleLine(String role);

  /// No description provided for @invitationEmailLine.
  ///
  /// In ar, this message translates to:
  /// **'الدعوة مرسلة إلى {email}'**
  String invitationEmailLine(String email);

  /// No description provided for @roleAdmin.
  ///
  /// In ar, this message translates to:
  /// **'مشرف'**
  String get roleAdmin;

  /// No description provided for @roleTeacher.
  ///
  /// In ar, this message translates to:
  /// **'معلّم'**
  String get roleTeacher;

  /// No description provided for @invitationSignIn.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول للقبول'**
  String get invitationSignIn;

  /// No description provided for @invitationRegister.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء حساب للقبول'**
  String get invitationRegister;

  /// No description provided for @invitationAccept.
  ///
  /// In ar, this message translates to:
  /// **'قبول الدعوة'**
  String get invitationAccept;

  /// No description provided for @invitationEmailMismatch.
  ///
  /// In ar, this message translates to:
  /// **'هذه الدعوة مرسلة إلى بريد إلكتروني آخر. سجّل الدخول بالبريد الذي وصلته عليه الدعوة.'**
  String get invitationEmailMismatch;

  /// No description provided for @logout.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get logout;

  /// No description provided for @menuTooltip.
  ///
  /// In ar, this message translates to:
  /// **'القائمة'**
  String get menuTooltip;

  /// No description provided for @institutionsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا تنتمي إلى أي مؤسسة بعد. أنشئ مؤسسة جديدة أو اطلب دعوة من المشرف.'**
  String get institutionsEmpty;

  /// No description provided for @createInstitution.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء مؤسسة'**
  String get createInstitution;

  /// No description provided for @createInstitutionTitle.
  ///
  /// In ar, this message translates to:
  /// **'مؤسسة جديدة'**
  String get createInstitutionTitle;

  /// No description provided for @institutionSettings.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات المؤسسة'**
  String get institutionSettings;

  /// No description provided for @institutionMembers.
  ///
  /// In ar, this message translates to:
  /// **'الأعضاء والدعوات'**
  String get institutionMembers;

  /// No description provided for @institutionNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم المؤسسة'**
  String get institutionNameLabel;

  /// No description provided for @institutionKindLabel.
  ///
  /// In ar, this message translates to:
  /// **'نوع المؤسسة'**
  String get institutionKindLabel;

  /// No description provided for @kindMosque.
  ///
  /// In ar, this message translates to:
  /// **'مسجد'**
  String get kindMosque;

  /// No description provided for @kindSchool.
  ///
  /// In ar, this message translates to:
  /// **'مدرسة'**
  String get kindSchool;

  /// No description provided for @kindOther.
  ///
  /// In ar, this message translates to:
  /// **'أخرى'**
  String get kindOther;

  /// No description provided for @cityLabel.
  ///
  /// In ar, this message translates to:
  /// **'المدينة (اختياري)'**
  String get cityLabel;

  /// No description provided for @defaultRiwayaLabel.
  ///
  /// In ar, this message translates to:
  /// **'الرواية الافتراضية'**
  String get defaultRiwayaLabel;

  /// No description provided for @riwayaWarsh.
  ///
  /// In ar, this message translates to:
  /// **'ورش'**
  String get riwayaWarsh;

  /// No description provided for @riwayaHafs.
  ///
  /// In ar, this message translates to:
  /// **'حفص'**
  String get riwayaHafs;

  /// No description provided for @revisionIntervalLabel.
  ///
  /// In ar, this message translates to:
  /// **'مدة المراجعة (بالأيام)'**
  String get revisionIntervalLabel;

  /// No description provided for @revisionIntervalInvalid.
  ///
  /// In ar, this message translates to:
  /// **'أدخل عددًا صحيحًا بين ١ و٣٦٥'**
  String get revisionIntervalInvalid;

  /// No description provided for @nameTooLong.
  ///
  /// In ar, this message translates to:
  /// **'الاسم طويل جدًا (٢٠٠ حرف كحد أقصى)'**
  String get nameTooLong;

  /// No description provided for @settingsSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ الإعدادات'**
  String get settingsSaved;

  /// No description provided for @notAllowed.
  ///
  /// In ar, this message translates to:
  /// **'ليست لديك صلاحية لعرض هذه الصفحة'**
  String get notAllowed;

  /// No description provided for @forbiddenError.
  ///
  /// In ar, this message translates to:
  /// **'ليست لديك صلاحية لتنفيذ هذا الإجراء'**
  String get forbiddenError;

  /// No description provided for @errLastAdmin.
  ///
  /// In ar, this message translates to:
  /// **'يجب أن تحتفظ المؤسسة بمشرف نشط واحد على الأقل'**
  String get errLastAdmin;

  /// No description provided for @errRiwayaLockEntries.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن تغيير الرواية الافتراضية لأن لدى طلاب يستخدمونها سجلات حفظ'**
  String get errRiwayaLockEntries;

  /// No description provided for @errRiwayaLockTarget.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن تغيير الرواية الافتراضية لأن لدى طلاب يستخدمونها مدى مستهدفًا'**
  String get errRiwayaLockTarget;

  /// No description provided for @errAlreadyMember.
  ///
  /// In ar, this message translates to:
  /// **'هذا الشخص عضو في المؤسسة بهذا الدور بالفعل'**
  String get errAlreadyMember;

  /// No description provided for @membersSection.
  ///
  /// In ar, this message translates to:
  /// **'الأعضاء'**
  String get membersSection;

  /// No description provided for @membersEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد أعضاء'**
  String get membersEmpty;

  /// No description provided for @statusActive.
  ///
  /// In ar, this message translates to:
  /// **'نشط'**
  String get statusActive;

  /// No description provided for @statusDisabled.
  ///
  /// In ar, this message translates to:
  /// **'معطّل'**
  String get statusDisabled;

  /// No description provided for @memberEditTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعديل العضو'**
  String get memberEditTitle;

  /// No description provided for @memberRolesLabel.
  ///
  /// In ar, this message translates to:
  /// **'الأدوار'**
  String get memberRolesLabel;

  /// No description provided for @memberActiveLabel.
  ///
  /// In ar, this message translates to:
  /// **'العضو نشط'**
  String get memberActiveLabel;

  /// No description provided for @memberNeedsRole.
  ///
  /// In ar, this message translates to:
  /// **'اختر دورًا واحدًا على الأقل'**
  String get memberNeedsRole;

  /// No description provided for @invitationsSection.
  ///
  /// In ar, this message translates to:
  /// **'الدعوات المعلّقة'**
  String get invitationsSection;

  /// No description provided for @invitationsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد دعوات معلّقة'**
  String get invitationsEmpty;

  /// No description provided for @inviteTitle.
  ///
  /// In ar, this message translates to:
  /// **'دعوة عضو جديد'**
  String get inviteTitle;

  /// No description provided for @inviteRoleLabel.
  ///
  /// In ar, this message translates to:
  /// **'الدور'**
  String get inviteRoleLabel;

  /// No description provided for @inviteSend.
  ///
  /// In ar, this message translates to:
  /// **'إرسال الدعوة'**
  String get inviteSend;

  /// No description provided for @inviteSent.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال الدعوة'**
  String get inviteSent;

  /// No description provided for @revokeInvitation.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الدعوة'**
  String get revokeInvitation;

  /// No description provided for @revokeConfirmTitle.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الدعوة؟'**
  String get revokeConfirmTitle;

  /// No description provided for @revokeConfirmBody.
  ///
  /// In ar, this message translates to:
  /// **'سيتم إلغاء الدعوة المرسلة إلى {email}.'**
  String revokeConfirmBody(String email);

  /// No description provided for @revokeConfirmYes.
  ///
  /// In ar, this message translates to:
  /// **'نعم، ألغِ الدعوة'**
  String get revokeConfirmYes;

  /// No description provided for @revokeConfirmNo.
  ///
  /// In ar, this message translates to:
  /// **'تراجع'**
  String get revokeConfirmNo;

  /// No description provided for @rangePickerTitle.
  ///
  /// In ar, this message translates to:
  /// **'تحديد المقطع'**
  String get rangePickerTitle;

  /// No description provided for @rangeTabUnits.
  ///
  /// In ar, this message translates to:
  /// **'بالوحدات'**
  String get rangeTabUnits;

  /// No description provided for @rangeTabCustom.
  ///
  /// In ar, this message translates to:
  /// **'مخصّص'**
  String get rangeTabCustom;

  /// No description provided for @rangeStartLabel.
  ///
  /// In ar, this message translates to:
  /// **'البداية'**
  String get rangeStartLabel;

  /// No description provided for @rangeEndLabel.
  ///
  /// In ar, this message translates to:
  /// **'النهاية'**
  String get rangeEndLabel;

  /// No description provided for @rangeExtendStart.
  ///
  /// In ar, this message translates to:
  /// **'تمديد البداية بوحدة'**
  String get rangeExtendStart;

  /// No description provided for @rangeShrinkStart.
  ///
  /// In ar, this message translates to:
  /// **'تقليص البداية بوحدة'**
  String get rangeShrinkStart;

  /// No description provided for @rangeExtendEnd.
  ///
  /// In ar, this message translates to:
  /// **'تمديد النهاية بوحدة'**
  String get rangeExtendEnd;

  /// No description provided for @rangeShrinkEnd.
  ///
  /// In ar, this message translates to:
  /// **'تقليص النهاية بوحدة'**
  String get rangeShrinkEnd;

  /// No description provided for @rangeConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد'**
  String get rangeConfirm;

  /// No description provided for @surahLabel.
  ///
  /// In ar, this message translates to:
  /// **'السورة'**
  String get surahLabel;

  /// No description provided for @ayahLabel.
  ///
  /// In ar, this message translates to:
  /// **'الآية'**
  String get ayahLabel;

  /// No description provided for @ayahInvalid.
  ///
  /// In ar, this message translates to:
  /// **'رقم الآية غير صحيح'**
  String get ayahInvalid;

  /// No description provided for @quranLoadFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل بيانات القرآن. تحقق من الاتصال ثم أعد المحاولة.'**
  String get quranLoadFailed;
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
      <String>['ar'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
