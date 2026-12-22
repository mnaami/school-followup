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
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// Application name shown in the title bar and task switcher
  ///
  /// In ar, this message translates to:
  /// **'متابعة الحفظ'**
  String get appTitle;

  /// Tagline under the app name in the brand lockup
  ///
  /// In ar, this message translates to:
  /// **'لحلقات تحفيظ القرآن'**
  String get appTagline;

  /// No description provided for @loading.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التحميل'**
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
  /// **'الحلقات'**
  String get classesTitle;

  /// No description provided for @classTitle.
  ///
  /// In ar, this message translates to:
  /// **'الحلقة'**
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

  /// No description provided for @switchInstitution.
  ///
  /// In ar, this message translates to:
  /// **'تبديل المؤسسة'**
  String get switchInstitution;

  /// No description provided for @offlineTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال'**
  String get offlineTitle;

  /// No description provided for @offlineBody.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال — نعيد المحاولة تلقائيًا عند عودة الشبكة. ما سُجّل على هذا الجهاز محفوظ.'**
  String get offlineBody;

  /// No description provided for @tooManyRequests.
  ///
  /// In ar, this message translates to:
  /// **'محاولات كثيرة، حاول مرة أخرى بعد قليل'**
  String get tooManyRequests;

  /// No description provided for @offlineRetry.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة الآن'**
  String get offlineRetry;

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

  /// No description provided for @classesEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا حلقات بعد'**
  String get classesEmpty;

  /// No description provided for @newClass.
  ///
  /// In ar, this message translates to:
  /// **'حلقة جديدة'**
  String get newClass;

  /// No description provided for @renameClass.
  ///
  /// In ar, this message translates to:
  /// **'تعديل اسم الحلقة'**
  String get renameClass;

  /// No description provided for @assignTeachers.
  ///
  /// In ar, this message translates to:
  /// **'تعيين المعلّمين'**
  String get assignTeachers;

  /// No description provided for @archiveClass.
  ///
  /// In ar, this message translates to:
  /// **'أرشفة الحلقة'**
  String get archiveClass;

  /// No description provided for @classNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم الحلقة'**
  String get classNameLabel;

  /// No description provided for @classStudentCount.
  ///
  /// In ar, this message translates to:
  /// **'عدد الطلاب: {count}'**
  String classStudentCount(int count);

  /// No description provided for @recordAction.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل حصة'**
  String get recordAction;

  /// No description provided for @overviewAction.
  ///
  /// In ar, this message translates to:
  /// **'نظرة عامة'**
  String get overviewAction;

  /// No description provided for @archiveClassTitle.
  ///
  /// In ar, this message translates to:
  /// **'أرشفة الحلقة؟'**
  String get archiveClassTitle;

  /// No description provided for @archiveClassBody.
  ///
  /// In ar, this message translates to:
  /// **'سيتم إخفاء الحلقة «{name}» من القائمة.'**
  String archiveClassBody(String name);

  /// No description provided for @archiveClassYes.
  ///
  /// In ar, this message translates to:
  /// **'نعم، أرشِف'**
  String get archiveClassYes;

  /// No description provided for @teachersTitle.
  ///
  /// In ar, this message translates to:
  /// **'معلّمو الحلقة'**
  String get teachersTitle;

  /// No description provided for @noTeachers.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد معلّمون نشطون في المؤسسة'**
  String get noTeachers;

  /// No description provided for @errClassHasStudents.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن أرشفة حلقة ما زال فيها طلاب. انقل الطلاب أولًا.'**
  String get errClassHasStudents;

  /// No description provided for @errClassArchived.
  ///
  /// In ar, this message translates to:
  /// **'هذه الحلقة مؤرشفة'**
  String get errClassArchived;

  /// No description provided for @errClassNameTaken.
  ///
  /// In ar, this message translates to:
  /// **'توجد حلقة بهذا الاسم بالفعل'**
  String get errClassNameTaken;

  /// No description provided for @errNotTeacher.
  ///
  /// In ar, this message translates to:
  /// **'هذا المستخدم ليس معلّمًا في المؤسسة'**
  String get errNotTeacher;

  /// No description provided for @studentsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد طلاب في هذه الحلقة'**
  String get studentsEmpty;

  /// No description provided for @newStudent.
  ///
  /// In ar, this message translates to:
  /// **'طالب جديد'**
  String get newStudent;

  /// No description provided for @editStudent.
  ///
  /// In ar, this message translates to:
  /// **'تعديل بيانات الطالب'**
  String get editStudent;

  /// No description provided for @moveStudent.
  ///
  /// In ar, this message translates to:
  /// **'نقل إلى حلقة أخرى'**
  String get moveStudent;

  /// No description provided for @deactivateStudent.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف الطالب'**
  String get deactivateStudent;

  /// No description provided for @setBaseline.
  ///
  /// In ar, this message translates to:
  /// **'نقطة البداية'**
  String get setBaseline;

  /// No description provided for @deactivateTitle.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف الطالب؟'**
  String get deactivateTitle;

  /// No description provided for @deactivateBody.
  ///
  /// In ar, this message translates to:
  /// **'سيتم إيقاف الطالب «{name}». تبقى سجلاته محفوظة.'**
  String deactivateBody(String name);

  /// No description provided for @deactivateYes.
  ///
  /// In ar, this message translates to:
  /// **'نعم، أوقِف'**
  String get deactivateYes;

  /// No description provided for @errAlreadyInClass.
  ///
  /// In ar, this message translates to:
  /// **'الطالب موجود في هذه الحلقة بالفعل'**
  String get errAlreadyInClass;

  /// No description provided for @errFutureDate.
  ///
  /// In ar, this message translates to:
  /// **'لا يجوز اختيار تاريخ في المستقبل'**
  String get errFutureDate;

  /// No description provided for @errBeforeEnrollment.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ سابق لبداية التسجيل الحالي في الحلقة'**
  String get errBeforeEnrollment;

  /// No description provided for @errStudentInactive.
  ///
  /// In ar, this message translates to:
  /// **'الطالب موقوف'**
  String get errStudentInactive;

  /// No description provided for @errRiwayaLockedEntries.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن تغيير الرواية بعد تسجيل حفظ لهذا الطالب'**
  String get errRiwayaLockedEntries;

  /// No description provided for @errInvalidTarget.
  ///
  /// In ar, this message translates to:
  /// **'المدى المستهدف غير صالح'**
  String get errInvalidTarget;

  /// No description provided for @errBaselineForbidden.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكنك تعديل نقطة البداية إلا إذا كنت مشرفًا أو معلّم حلقة الطالب'**
  String get errBaselineForbidden;

  /// No description provided for @studentNewTitle.
  ///
  /// In ar, this message translates to:
  /// **'طالب جديد'**
  String get studentNewTitle;

  /// No description provided for @studentEditTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الطالب'**
  String get studentEditTitle;

  /// No description provided for @firstNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get firstNameLabel;

  /// No description provided for @lastNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'اللقب'**
  String get lastNameLabel;

  /// No description provided for @genderLabel.
  ///
  /// In ar, this message translates to:
  /// **'الجنس'**
  String get genderLabel;

  /// No description provided for @genderMale.
  ///
  /// In ar, this message translates to:
  /// **'ذكر'**
  String get genderMale;

  /// No description provided for @genderFemale.
  ///
  /// In ar, this message translates to:
  /// **'أنثى'**
  String get genderFemale;

  /// No description provided for @birthDateLabel.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الميلاد (اختياري)'**
  String get birthDateLabel;

  /// No description provided for @clearField.
  ///
  /// In ar, this message translates to:
  /// **'مسح'**
  String get clearField;

  /// No description provided for @riwayaLabel.
  ///
  /// In ar, this message translates to:
  /// **'الرواية'**
  String get riwayaLabel;

  /// No description provided for @riwayaInstitutionDefault.
  ///
  /// In ar, this message translates to:
  /// **'حسب المؤسسة ({riwaya})'**
  String riwayaInstitutionDefault(String riwaya);

  /// No description provided for @directionLabel.
  ///
  /// In ar, this message translates to:
  /// **'اتجاه الحفظ'**
  String get directionLabel;

  /// No description provided for @directionBackward.
  ///
  /// In ar, this message translates to:
  /// **'من الناس إلى الفاتحة'**
  String get directionBackward;

  /// No description provided for @directionForward.
  ///
  /// In ar, this message translates to:
  /// **'من الفاتحة إلى الناس'**
  String get directionForward;

  /// No description provided for @trackingUnitLabel.
  ///
  /// In ar, this message translates to:
  /// **'وحدة المتابعة'**
  String get trackingUnitLabel;

  /// No description provided for @unitSurah.
  ///
  /// In ar, this message translates to:
  /// **'سورة'**
  String get unitSurah;

  /// No description provided for @unitJuz.
  ///
  /// In ar, this message translates to:
  /// **'جزء'**
  String get unitJuz;

  /// No description provided for @unitHizb.
  ///
  /// In ar, this message translates to:
  /// **'حزب'**
  String get unitHizb;

  /// No description provided for @unitThumn.
  ///
  /// In ar, this message translates to:
  /// **'ثمن'**
  String get unitThumn;

  /// No description provided for @unitRub.
  ///
  /// In ar, this message translates to:
  /// **'ربع'**
  String get unitRub;

  /// No description provided for @unitCustom.
  ///
  /// In ar, this message translates to:
  /// **'مخصص'**
  String get unitCustom;

  /// No description provided for @targetRangeLabel.
  ///
  /// In ar, this message translates to:
  /// **'المدى المستهدف (اختياري)'**
  String get targetRangeLabel;

  /// No description provided for @targetRangeNone.
  ///
  /// In ar, this message translates to:
  /// **'بدون مدى مستهدف'**
  String get targetRangeNone;

  /// No description provided for @targetRangePick.
  ///
  /// In ar, this message translates to:
  /// **'تحديد المدى'**
  String get targetRangePick;

  /// No description provided for @moveTitle.
  ///
  /// In ar, this message translates to:
  /// **'نقل الطالب'**
  String get moveTitle;

  /// No description provided for @moveClassLabel.
  ///
  /// In ar, this message translates to:
  /// **'الحلقة الجديدة'**
  String get moveClassLabel;

  /// No description provided for @moveDateLabel.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ النقل'**
  String get moveDateLabel;

  /// No description provided for @moveNoClasses.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد حلقات أخرى متاحة'**
  String get moveNoClasses;

  /// No description provided for @moveConfirm.
  ///
  /// In ar, this message translates to:
  /// **'نقل'**
  String get moveConfirm;

  /// No description provided for @baselineTitle.
  ///
  /// In ar, this message translates to:
  /// **'نقطة البداية'**
  String get baselineTitle;

  /// No description provided for @baselineReplaceNote.
  ///
  /// In ar, this message translates to:
  /// **'الحفظ يستبدل نقطة البداية السابقة بالكامل.'**
  String get baselineReplaceNote;

  /// No description provided for @baselineAddRange.
  ///
  /// In ar, this message translates to:
  /// **'إضافة مقطع'**
  String get baselineAddRange;

  /// No description provided for @baselineDateLabel.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ نقطة البداية'**
  String get baselineDateLabel;

  /// No description provided for @baselineEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لم تُضف أي مقاطع بعد'**
  String get baselineEmpty;

  /// No description provided for @removeRange.
  ///
  /// In ar, this message translates to:
  /// **'حذف المقطع'**
  String get removeRange;

  /// No description provided for @clearBaseline.
  ///
  /// In ar, this message translates to:
  /// **'مسح نقطة البداية'**
  String get clearBaseline;

  /// No description provided for @clearBaselineTitle.
  ///
  /// In ar, this message translates to:
  /// **'مسح نقطة البداية؟'**
  String get clearBaselineTitle;

  /// No description provided for @clearBaselineBody.
  ///
  /// In ar, this message translates to:
  /// **'سيتم حذف نقطة البداية المسجلة لهذا الطالب ولا يمكن التراجع عن ذلك.'**
  String get clearBaselineBody;

  /// No description provided for @clearBaselineYes.
  ///
  /// In ar, this message translates to:
  /// **'نعم، امسح'**
  String get clearBaselineYes;

  /// No description provided for @outboxBadgeTooltip.
  ///
  /// In ar, this message translates to:
  /// **'حصص بانتظار الإرسال'**
  String get outboxBadgeTooltip;

  /// No description provided for @outboxBadgeFailedTooltip.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر إرسال بعض الحصص'**
  String get outboxBadgeFailedTooltip;

  /// No description provided for @outboxSheetTitle.
  ///
  /// In ar, this message translates to:
  /// **'الحصص غير المرسلة'**
  String get outboxSheetTitle;

  /// No description provided for @outboxPendingSection.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار الإرسال'**
  String get outboxPendingSection;

  /// No description provided for @outboxFailedSection.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر إرسالها'**
  String get outboxFailedSection;

  /// No description provided for @outboxSending.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ الإرسال…'**
  String get outboxSending;

  /// No description provided for @outboxWaiting.
  ///
  /// In ar, this message translates to:
  /// **'ستُرسل تلقائيًا عند توفّر الاتصال'**
  String get outboxWaiting;

  /// No description provided for @outboxEmpty.
  ///
  /// In ar, this message translates to:
  /// **'كل الحصص أُرسلت.'**
  String get outboxEmpty;

  /// No description provided for @outboxUntitled.
  ///
  /// In ar, this message translates to:
  /// **'حصة محفوظة في {time}'**
  String outboxUntitled(String time);

  /// No description provided for @outboxDiscard.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get outboxDiscard;

  /// No description provided for @outboxDiscardTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف الحصة غير المرسلة؟'**
  String get outboxDiscardTitle;

  /// No description provided for @outboxDiscardBody.
  ///
  /// In ar, this message translates to:
  /// **'لم تصل هذه الحصة إلى الخادم، وسيضيع ما سُجّل فيها نهائيًا.'**
  String get outboxDiscardBody;

  /// No description provided for @outboxDiscardYes.
  ///
  /// In ar, this message translates to:
  /// **'نعم، احذف'**
  String get outboxDiscardYes;

  /// No description provided for @outboxErrorGone.
  ///
  /// In ar, this message translates to:
  /// **'حذف المسؤول هذه الحصة من الخادم، فلم تُحفظ التعديلات.'**
  String get outboxErrorGone;

  /// No description provided for @outboxErrorInvalid.
  ///
  /// In ar, this message translates to:
  /// **'رفض الخادم بيانات هذه الحصة لأنها غير صالحة.'**
  String get outboxErrorInvalid;

  /// No description provided for @outboxErrorForbidden.
  ///
  /// In ar, this message translates to:
  /// **'ليست لديك صلاحية تسجيل هذه الحصة.'**
  String get outboxErrorForbidden;

  /// No description provided for @outboxErrorNotFound.
  ///
  /// In ar, this message translates to:
  /// **'لم تعد الحلقة أو أحد الطلاب موجودًا على الخادم.'**
  String get outboxErrorNotFound;

  /// No description provided for @outboxErrorConflict.
  ///
  /// In ar, this message translates to:
  /// **'تتعارض هذه الحصة مع بيانات محفوظة على الخادم.'**
  String get outboxErrorConflict;

  /// No description provided for @outboxUnreadable.
  ///
  /// In ar, this message translates to:
  /// **'تعذّرت قراءة بعض الحصص المحفوظة على هذا الجهاز (عددها {count})، فلن تُرسل. بقيت محفوظة ولم تُحذف.'**
  String outboxUnreadable(int count);

  /// No description provided for @outboxReadFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّرت قراءة الحصص المحفوظة على هذا الجهاز، فقد توجد حصص لم تُرسل.'**
  String get outboxReadFailed;

  /// No description provided for @logoutUnsentTitle.
  ///
  /// In ar, this message translates to:
  /// **'حصص لم تُرسل بعد'**
  String get logoutUnsentTitle;

  /// No description provided for @logoutUnsentBody.
  ///
  /// In ar, this message translates to:
  /// **'لديك حصص لم تُرسل بعد إلى الخادم (عددها {count}). إذا خرجت ستبقى محفوظة على هذا الجهاز، ولن تُرسل إلا عندما تدخل بحسابك مرة أخرى على هذا الجهاز.'**
  String logoutUnsentBody(int count);

  /// No description provided for @logoutUnknownTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر التحقق من الحصص غير المرسلة'**
  String get logoutUnknownTitle;

  /// No description provided for @logoutUnknownBody.
  ///
  /// In ar, this message translates to:
  /// **'لم نستطع معرفة إن كانت لديك حصص لم تُرسل بعد إلى الخادم. إذا خرجت فقد تبقى حصص على هذا الجهاز ولن تُرسل إلا عندما تدخل بحسابك مرة أخرى عليه.'**
  String get logoutUnknownBody;

  /// No description provided for @logoutAnyway.
  ///
  /// In ar, this message translates to:
  /// **'الخروج على أي حال'**
  String get logoutAnyway;

  /// No description provided for @recordNew.
  ///
  /// In ar, this message translates to:
  /// **'حفظ جديد'**
  String get recordNew;

  /// No description provided for @recordRevision.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة'**
  String get recordRevision;

  /// No description provided for @recordAddRevision.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة'**
  String get recordAddRevision;

  /// No description provided for @recordAddRevisionFor.
  ///
  /// In ar, this message translates to:
  /// **'إضافة مراجعة لـ {name}'**
  String recordAddRevisionFor(String name);

  /// No description provided for @recordRemoveRevision.
  ///
  /// In ar, this message translates to:
  /// **'حذف المراجعة'**
  String get recordRemoveRevision;

  /// No description provided for @recordNoRange.
  ///
  /// In ar, this message translates to:
  /// **'—'**
  String get recordNoRange;

  /// No description provided for @recordPickRangeFor.
  ///
  /// In ar, this message translates to:
  /// **'اختيار مقطع {kind} لـ {name}'**
  String recordPickRangeFor(String kind, String name);

  /// No description provided for @attendancePresent.
  ///
  /// In ar, this message translates to:
  /// **'حاضر'**
  String get attendancePresent;

  /// No description provided for @attendanceAbsent.
  ///
  /// In ar, this message translates to:
  /// **'غائب'**
  String get attendanceAbsent;

  /// No description provided for @attendanceLate.
  ///
  /// In ar, this message translates to:
  /// **'متأخر'**
  String get attendanceLate;

  /// No description provided for @attendanceExcused.
  ///
  /// In ar, this message translates to:
  /// **'معذور'**
  String get attendanceExcused;

  /// No description provided for @recordAttendanceFor.
  ///
  /// In ar, this message translates to:
  /// **'حضور {name}: {state}. انقر للتغيير'**
  String recordAttendanceFor(String name, String state);

  /// No description provided for @recordRatingFor.
  ///
  /// In ar, this message translates to:
  /// **'{level} لـ {name}'**
  String recordRatingFor(String level, String name);

  /// No description provided for @recordRevisionRatingFor.
  ///
  /// In ar, this message translates to:
  /// **'{level} لمراجعة {name}'**
  String recordRevisionRatingFor(String level, String name);

  /// No description provided for @recordNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة'**
  String get recordNote;

  /// No description provided for @recordNoteFor.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة عن {name}'**
  String recordNoteFor(String name);

  /// No description provided for @recordNotesTitle.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات عن {name}'**
  String recordNotesTitle(String name);

  /// No description provided for @recordMistakesNote.
  ///
  /// In ar, this message translates to:
  /// **'الأخطاء (سيراها الولي لاحقًا)'**
  String get recordMistakesNote;

  /// No description provided for @recordMistakesFor.
  ///
  /// In ar, this message translates to:
  /// **'أخطاء {kind} — {name}'**
  String recordMistakesFor(String kind, String name);

  /// No description provided for @recordTeacherNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة المعلّم (سيراها الولي)'**
  String get recordTeacherNote;

  /// No description provided for @recordPrivateNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة خاصة (للمشرفين والمعلّمين فقط)'**
  String get recordPrivateNote;

  /// No description provided for @recordSessionNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة الحصة'**
  String get recordSessionNote;

  /// No description provided for @recordSessionNoteHint.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة عامة عن الحصة كلها'**
  String get recordSessionNoteHint;

  /// No description provided for @recordSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم الحفظ — سيُرسل تلقائيًا'**
  String get recordSaved;

  /// No description provided for @recordSaveFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الحفظ على هذا الجهاز، فلم تُحفظ الحصة. حاول مجددًا.'**
  String get recordSaveFailed;

  /// No description provided for @recordSaveSignedOut.
  ///
  /// In ar, this message translates to:
  /// **'انتهت جلستك، فلم تُحفظ الحصة. سجّل الدخول ثم احفظ مجددًا.'**
  String get recordSaveSignedOut;

  /// No description provided for @recordExistingBanner.
  ///
  /// In ar, this message translates to:
  /// **'يوجد تسجيل سابق لهذا اليوم'**
  String get recordExistingBanner;

  /// No description provided for @recordOpenExisting.
  ///
  /// In ar, this message translates to:
  /// **'فتح'**
  String get recordOpenExisting;

  /// No description provided for @recordOpenFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر فتح التسجيل السابق. حاول مجددًا.'**
  String get recordOpenFailed;

  /// No description provided for @recordUnsavedTitle.
  ///
  /// In ar, this message translates to:
  /// **'تغييرات غير محفوظة'**
  String get recordUnsavedTitle;

  /// No description provided for @recordUnsavedBody.
  ///
  /// In ar, this message translates to:
  /// **'لم تحفظ تعديلاتك على هذه الحصة. هل تريد تركها؟'**
  String get recordUnsavedBody;

  /// No description provided for @recordUnsavedDiscard.
  ///
  /// In ar, this message translates to:
  /// **'ترك التعديلات'**
  String get recordUnsavedDiscard;

  /// No description provided for @recordUnsavedStay.
  ///
  /// In ar, this message translates to:
  /// **'متابعة التسجيل'**
  String get recordUnsavedStay;

  /// No description provided for @recordForbidden.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكنك تسجيل حصص هذه الحلقة إلا إذا كنت مشرفًا أو معلّمًا لها.'**
  String get recordForbidden;

  /// No description provided for @recordNoStudents.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد طلاب في هذه الحلقة في هذا التاريخ.'**
  String get recordNoStudents;

  /// No description provided for @recordSubject.
  ///
  /// In ar, this message translates to:
  /// **'المادة'**
  String get recordSubject;

  /// No description provided for @recordDate.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ'**
  String get recordDate;

  /// No description provided for @recordHeader.
  ///
  /// In ar, this message translates to:
  /// **'{className} • {subject} • {date}'**
  String recordHeader(String className, String subject, String date);

  /// No description provided for @recordStructureUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل بيانات المصحف لهذه الرواية، فلا يمكن تغيير المقطع الآن. تحقق من الاتصال وحاول لاحقًا.'**
  String get recordStructureUnavailable;

  /// No description provided for @recordDroppedStudents.
  ///
  /// In ar, this message translates to:
  /// **'تمت إزالة {count} من التلاميذ الذين لم يعودوا في هذه الحلقة'**
  String recordDroppedStudents(int count);

  /// No description provided for @progressPercentLabel.
  ///
  /// In ar, this message translates to:
  /// **'نسبة الحفظ'**
  String get progressPercentLabel;

  /// No description provided for @progressTargetLabel.
  ///
  /// In ar, this message translates to:
  /// **'الهدف'**
  String get progressTargetLabel;

  /// No description provided for @progressReached.
  ///
  /// In ar, this message translates to:
  /// **'وصل إلى'**
  String get progressReached;

  /// No description provided for @progressNext.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get progressNext;

  /// No description provided for @progressNothingYet.
  ///
  /// In ar, this message translates to:
  /// **'لا شيء بعد'**
  String get progressNothingYet;

  /// No description provided for @hizbMapTitle.
  ///
  /// In ar, this message translates to:
  /// **'خريطة الأحزاب'**
  String get hizbMapTitle;

  /// No description provided for @hizbCellLabel.
  ///
  /// In ar, this message translates to:
  /// **'الحزب {n}'**
  String hizbCellLabel(int n);

  /// No description provided for @percentValue.
  ///
  /// In ar, this message translates to:
  /// **'{value}٪'**
  String percentValue(String value);

  /// No description provided for @hizbCellSemantics.
  ///
  /// In ar, this message translates to:
  /// **'{cell}، {percent}'**
  String hizbCellSemantics(String cell, String percent);

  /// No description provided for @hizbCellSemanticsRevision.
  ///
  /// In ar, this message translates to:
  /// **'{cell}، {percent}، {note}'**
  String hizbCellSemanticsRevision(String cell, String percent, String note);

  /// No description provided for @hizbInfo.
  ///
  /// In ar, this message translates to:
  /// **'الحزب {n} — نسبة الحفظ {percent}'**
  String hizbInfo(int n, String percent);

  /// No description provided for @hizbNeedsRevisionNote.
  ///
  /// In ar, this message translates to:
  /// **'يحتاج مراجعة'**
  String get hizbNeedsRevisionNote;

  /// No description provided for @legendMemorized.
  ///
  /// In ar, this message translates to:
  /// **'محفوظ'**
  String get legendMemorized;

  /// No description provided for @legendPartial.
  ///
  /// In ar, this message translates to:
  /// **'محفوظ جزئيًا'**
  String get legendPartial;

  /// No description provided for @legendNone.
  ///
  /// In ar, this message translates to:
  /// **'لم يُحفظ'**
  String get legendNone;

  /// No description provided for @legendRevision.
  ///
  /// In ar, this message translates to:
  /// **'يحتاج مراجعة'**
  String get legendRevision;

  /// No description provided for @revisionTitle.
  ///
  /// In ar, this message translates to:
  /// **'للمراجعة'**
  String get revisionTitle;

  /// No description provided for @revisionEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مقاطع تحتاج مراجعة'**
  String get revisionEmpty;

  /// No description provided for @revisionSince.
  ///
  /// In ar, this message translates to:
  /// **'منذ {date}'**
  String revisionSince(String date);

  /// No description provided for @weakMarker.
  ///
  /// In ar, this message translates to:
  /// **'ضعيف'**
  String get weakMarker;

  /// No description provided for @historyTitle.
  ///
  /// In ar, this message translates to:
  /// **'السجل'**
  String get historyTitle;

  /// No description provided for @historyEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد سجل بعد'**
  String get historyEmpty;

  /// No description provided for @historyShowMore.
  ///
  /// In ar, this message translates to:
  /// **'عرض المزيد'**
  String get historyShowMore;

  /// No description provided for @kindNew.
  ///
  /// In ar, this message translates to:
  /// **'حفظ جديد'**
  String get kindNew;

  /// No description provided for @kindRevision.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة'**
  String get kindRevision;

  /// No description provided for @kindBaseline.
  ///
  /// In ar, this message translates to:
  /// **'نقطة البداية'**
  String get kindBaseline;

  /// No description provided for @noteMistakes.
  ///
  /// In ar, this message translates to:
  /// **'الأخطاء: {note}'**
  String noteMistakes(String note);

  /// No description provided for @noteTeacher.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة: {note}'**
  String noteTeacher(String note);

  /// No description provided for @notePrivate.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة خاصة: {note}'**
  String notePrivate(String note);

  /// No description provided for @staffOnly.
  ///
  /// In ar, this message translates to:
  /// **'للمعلّمين فقط'**
  String get staffOnly;

  /// No description provided for @overviewStreakPresent.
  ///
  /// In ar, this message translates to:
  /// **'حضور متتالٍ: {n}'**
  String overviewStreakPresent(int n);

  /// No description provided for @overviewStreakAbsent.
  ///
  /// In ar, this message translates to:
  /// **'غياب متتالٍ: {n}'**
  String overviewStreakAbsent(int n);

  /// No description provided for @overviewRevisionCount.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة: {n}'**
  String overviewRevisionCount(int n);

  /// No description provided for @overviewNoResult.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد نتيجة بعد'**
  String get overviewNoResult;

  /// No description provided for @parentsTitle.
  ///
  /// In ar, this message translates to:
  /// **'أولياء الأمور'**
  String get parentsTitle;

  /// No description provided for @parentsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد أولياء أمور مرتبطون'**
  String get parentsEmpty;

  /// No description provided for @parentAddTitle.
  ///
  /// In ar, this message translates to:
  /// **'إضافة ولي أمر'**
  String get parentAddTitle;

  /// No description provided for @parentAddSubmit.
  ///
  /// In ar, this message translates to:
  /// **'إضافة'**
  String get parentAddSubmit;

  /// No description provided for @parentPending.
  ///
  /// In ar, this message translates to:
  /// **'دعوة بانتظار القبول'**
  String get parentPending;

  /// No description provided for @parentExpires.
  ///
  /// In ar, this message translates to:
  /// **'تنتهي في {date}'**
  String parentExpires(String date);

  /// No description provided for @parentLinked.
  ///
  /// In ar, this message translates to:
  /// **'تم ربط ولي الأمر'**
  String get parentLinked;

  /// No description provided for @parentInvited.
  ///
  /// In ar, this message translates to:
  /// **'أُرسلت دعوة إلى {email}'**
  String parentInvited(String email);

  /// No description provided for @parentRemoveTitle.
  ///
  /// In ar, this message translates to:
  /// **'إزالة ولي الأمر'**
  String get parentRemoveTitle;

  /// No description provided for @parentRemoveBody.
  ///
  /// In ar, this message translates to:
  /// **'إزالة {name}؟ لن يرى بيانات الطالب بعد الآن'**
  String parentRemoveBody(String name);

  /// No description provided for @parentRemoveYes.
  ///
  /// In ar, this message translates to:
  /// **'إزالة'**
  String get parentRemoveYes;

  /// No description provided for @relationLabel.
  ///
  /// In ar, this message translates to:
  /// **'صلة القرابة'**
  String get relationLabel;

  /// No description provided for @relationRequired.
  ///
  /// In ar, this message translates to:
  /// **'اختر صلة القرابة'**
  String get relationRequired;

  /// No description provided for @relationFather.
  ///
  /// In ar, this message translates to:
  /// **'أب'**
  String get relationFather;

  /// No description provided for @relationMother.
  ///
  /// In ar, this message translates to:
  /// **'أم'**
  String get relationMother;

  /// No description provided for @relationGuardian.
  ///
  /// In ar, this message translates to:
  /// **'ولي'**
  String get relationGuardian;

  /// No description provided for @childrenTitle.
  ///
  /// In ar, this message translates to:
  /// **'أبنائي'**
  String get childrenTitle;

  /// No description provided for @childrenEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد أبناء مرتبطون بحسابك بعد'**
  String get childrenEmpty;

  /// No description provided for @myInstitutions.
  ///
  /// In ar, this message translates to:
  /// **'مؤسساتي'**
  String get myInstitutions;

  /// No description provided for @childPlace.
  ///
  /// In ar, this message translates to:
  /// **'{institution} · {className}'**
  String childPlace(String institution, String className);

  /// No description provided for @childReachedLine.
  ///
  /// In ar, this message translates to:
  /// **'وصل إلى: {reached}'**
  String childReachedLine(String reached);

  /// No description provided for @childUnlinked.
  ///
  /// In ar, this message translates to:
  /// **'لم يعد بإمكانك عرض هذا الطالب'**
  String get childUnlinked;

  /// No description provided for @backToChildren.
  ///
  /// In ar, this message translates to:
  /// **'العودة إلى أبنائي'**
  String get backToChildren;

  /// No description provided for @invitationParentFor.
  ///
  /// In ar, this message translates to:
  /// **'دعوة لمتابعة أبنائك في {institution}'**
  String invitationParentFor(String institution);

  /// No description provided for @notificationsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get notificationsTitle;

  /// No description provided for @notificationsMarkAllRead.
  ///
  /// In ar, this message translates to:
  /// **'تحديد الكل كمقروء'**
  String get notificationsMarkAllRead;

  /// No description provided for @notificationsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا إشعارات بعد'**
  String get notificationsEmpty;

  /// No description provided for @notificationsBadgeCapped.
  ///
  /// In ar, this message translates to:
  /// **'99+'**
  String get notificationsBadgeCapped;

  /// No description provided for @notificationsBellLabel.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات، {n} غير مقروءة'**
  String notificationsBellLabel(int n);

  /// No description provided for @dateToday.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get dateToday;

  /// No description provided for @dateYesterday.
  ///
  /// In ar, this message translates to:
  /// **'أمس'**
  String get dateYesterday;

  /// No description provided for @weekdayMonday.
  ///
  /// In ar, this message translates to:
  /// **'الاثنين'**
  String get weekdayMonday;

  /// No description provided for @weekdayTuesday.
  ///
  /// In ar, this message translates to:
  /// **'الثلاثاء'**
  String get weekdayTuesday;

  /// No description provided for @weekdayWednesday.
  ///
  /// In ar, this message translates to:
  /// **'الأربعاء'**
  String get weekdayWednesday;

  /// No description provided for @weekdayThursday.
  ///
  /// In ar, this message translates to:
  /// **'الخميس'**
  String get weekdayThursday;

  /// No description provided for @weekdayFriday.
  ///
  /// In ar, this message translates to:
  /// **'الجمعة'**
  String get weekdayFriday;

  /// No description provided for @weekdaySaturday.
  ///
  /// In ar, this message translates to:
  /// **'السبت'**
  String get weekdaySaturday;

  /// No description provided for @weekdaySunday.
  ///
  /// In ar, this message translates to:
  /// **'الأحد'**
  String get weekdaySunday;

  /// No description provided for @countOf.
  ///
  /// In ar, this message translates to:
  /// **'{done} من {total}'**
  String countOf(int done, int total);

  /// No description provided for @hizbOfTotal.
  ///
  /// In ar, this message translates to:
  /// **'{count} من {total} حزبًا'**
  String hizbOfTotal(String count, int total);

  /// No description provided for @noValue.
  ///
  /// In ar, this message translates to:
  /// **'—'**
  String get noValue;

  /// No description provided for @seeAll.
  ///
  /// In ar, this message translates to:
  /// **'عرض الكل'**
  String get seeAll;

  /// No description provided for @monthJanuary.
  ///
  /// In ar, this message translates to:
  /// **'يناير'**
  String get monthJanuary;

  /// No description provided for @monthFebruary.
  ///
  /// In ar, this message translates to:
  /// **'فبراير'**
  String get monthFebruary;

  /// No description provided for @monthMarch.
  ///
  /// In ar, this message translates to:
  /// **'مارس'**
  String get monthMarch;

  /// No description provided for @monthApril.
  ///
  /// In ar, this message translates to:
  /// **'أبريل'**
  String get monthApril;

  /// No description provided for @monthMay.
  ///
  /// In ar, this message translates to:
  /// **'مايو'**
  String get monthMay;

  /// No description provided for @monthJune.
  ///
  /// In ar, this message translates to:
  /// **'يونيو'**
  String get monthJune;

  /// No description provided for @monthJuly.
  ///
  /// In ar, this message translates to:
  /// **'يوليو'**
  String get monthJuly;

  /// No description provided for @monthAugust.
  ///
  /// In ar, this message translates to:
  /// **'أغسطس'**
  String get monthAugust;

  /// No description provided for @monthSeptember.
  ///
  /// In ar, this message translates to:
  /// **'سبتمبر'**
  String get monthSeptember;

  /// No description provided for @monthOctober.
  ///
  /// In ar, this message translates to:
  /// **'أكتوبر'**
  String get monthOctober;

  /// No description provided for @monthNovember.
  ///
  /// In ar, this message translates to:
  /// **'نوفمبر'**
  String get monthNovember;

  /// No description provided for @monthDecember.
  ///
  /// In ar, this message translates to:
  /// **'ديسمبر'**
  String get monthDecember;

  /// No description provided for @homeDayLine.
  ///
  /// In ar, this message translates to:
  /// **'{weekday} {day} {month}'**
  String homeDayLine(String weekday, int day, String month);

  /// No description provided for @homeActionFollowUp.
  ///
  /// In ar, this message translates to:
  /// **'المتابعة'**
  String get homeActionFollowUp;

  /// No description provided for @kpiDeltaUp.
  ///
  /// In ar, this message translates to:
  /// **'ارتفاع {value}'**
  String kpiDeltaUp(String value);

  /// No description provided for @kpiDeltaDown.
  ///
  /// In ar, this message translates to:
  /// **'انخفاض {value}'**
  String kpiDeltaDown(String value);

  /// No description provided for @homeKpiRecordedToday.
  ///
  /// In ar, this message translates to:
  /// **'حصص مسجّلة اليوم'**
  String get homeKpiRecordedToday;

  /// No description provided for @homeKpiAttendance7d.
  ///
  /// In ar, this message translates to:
  /// **'الحضور (7 أيام)'**
  String get homeKpiAttendance7d;

  /// No description provided for @homeKpiNewHizbMonth.
  ///
  /// In ar, this message translates to:
  /// **'أحزاب جديدة (الشهر)'**
  String get homeKpiNewHizbMonth;

  /// No description provided for @homeFollowUp.
  ///
  /// In ar, this message translates to:
  /// **'يحتاجون متابعة'**
  String get homeFollowUp;

  /// No description provided for @homeMyClasses.
  ///
  /// In ar, this message translates to:
  /// **'حلقاتي'**
  String get homeMyClasses;

  /// No description provided for @homeClassStudents.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{لا طلاب} =1{طالب واحد} =2{طالبان} few{{count} طلاب} many{{count} طالبًا} other{{count} طالب}}'**
  String homeClassStudents(int count);

  /// No description provided for @homeClassLine.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{لا طلاب} =1{طالب واحد} =2{طالبان} few{{count} طلاب} many{{count} طالبًا} other{{count} طالب}} · آخر حصة {date}'**
  String homeClassLine(int count, String date);

  /// No description provided for @homeRecordedToday.
  ///
  /// In ar, this message translates to:
  /// **'تمّ اليوم'**
  String get homeRecordedToday;

  /// No description provided for @homeNoSessionsYet.
  ///
  /// In ar, this message translates to:
  /// **'لا حصص بعد'**
  String get homeNoSessionsYet;

  /// No description provided for @homeNotRecordedToday.
  ///
  /// In ar, this message translates to:
  /// **'لم تُسجَّل اليوم'**
  String get homeNotRecordedToday;

  /// No description provided for @followUpAbsentTwice.
  ///
  /// In ar, this message translates to:
  /// **'غائب آخر حصتين'**
  String get followUpAbsentTwice;

  /// No description provided for @followUpWeakRevision.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة ضعيفة تحتاج إعادة'**
  String get followUpWeakRevision;

  /// No description provided for @followUpNoNewMemorization.
  ///
  /// In ar, this message translates to:
  /// **'لا حفظ جديد منذ 14 يومًا'**
  String get followUpNoNewMemorization;

  /// No description provided for @followUpPillAbsent.
  ///
  /// In ar, this message translates to:
  /// **'غياب'**
  String get followUpPillAbsent;

  /// No description provided for @followUpPillRevision.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة'**
  String get followUpPillRevision;

  /// No description provided for @followUpPillMemorization.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get followUpPillMemorization;

  /// No description provided for @followUpEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا أحد يحتاج متابعة الآن'**
  String get followUpEmpty;

  /// No description provided for @teacherNoClasses.
  ///
  /// In ar, this message translates to:
  /// **'لا حلقات مسندة إليك بعد'**
  String get teacherNoClasses;

  /// No description provided for @teacherNoClassesHint.
  ///
  /// In ar, this message translates to:
  /// **'عندما يسند إليك مدير المؤسسة حلقة ستظهر هنا.'**
  String get teacherNoClassesHint;

  /// No description provided for @adminRoleLine.
  ///
  /// In ar, this message translates to:
  /// **'{institution} · مدير'**
  String adminRoleLine(String institution);

  /// No description provided for @adminOverviewTitle.
  ///
  /// In ar, this message translates to:
  /// **'نظرة عامة'**
  String get adminOverviewTitle;

  /// No description provided for @adminKpiStudents.
  ///
  /// In ar, this message translates to:
  /// **'الطلاب'**
  String get adminKpiStudents;

  /// No description provided for @adminKpiClasses.
  ///
  /// In ar, this message translates to:
  /// **'الحلقات'**
  String get adminKpiClasses;

  /// No description provided for @adminKpiSessionsWeek.
  ///
  /// In ar, this message translates to:
  /// **'حصص هذا الأسبوع'**
  String get adminKpiSessionsWeek;

  /// No description provided for @adminClassesSection.
  ///
  /// In ar, this message translates to:
  /// **'الحلقات'**
  String get adminClassesSection;

  /// No description provided for @adminManage.
  ///
  /// In ar, this message translates to:
  /// **'إدارة'**
  String get adminManage;

  /// No description provided for @adminStaleDays.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =0{لا حصص اليوم} =1{لا حصص منذ يوم} =2{لا حصص منذ يومين} few{لا حصص منذ {n} أيام} many{لا حصص منذ {n} يومًا} other{لا حصص منذ {n} يوم}}'**
  String adminStaleDays(int n);

  /// No description provided for @adminPendingTitle.
  ///
  /// In ar, this message translates to:
  /// **'دعوات معلّقة'**
  String get adminPendingTitle;

  /// No description provided for @adminPendingRow.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =0{لا دعوات معلّقة} =1{دعوة واحدة لم تُقبل بعد} =2{دعوتان لم تُقبلا بعد} few{{n} دعوات لم تُقبل بعد} many{{n} دعوة لم تُقبل بعد} other{{n} دعوة لم تُقبل بعد}}'**
  String adminPendingRow(int n);

  /// No description provided for @adminView.
  ///
  /// In ar, this message translates to:
  /// **'عرض'**
  String get adminView;

  /// No description provided for @adminSummaryTitle.
  ///
  /// In ar, this message translates to:
  /// **'ملخص المؤسسة'**
  String get adminSummaryTitle;

  /// No description provided for @adminSummaryStale.
  ///
  /// In ar, this message translates to:
  /// **'حلقات بلا حصص حديثة: {n}'**
  String adminSummaryStale(int n);

  /// No description provided for @adminSummaryPending.
  ///
  /// In ar, this message translates to:
  /// **'دعوات لم تُقبل بعد: {n}'**
  String adminSummaryPending(int n);

  /// No description provided for @parentRoleLine.
  ///
  /// In ar, this message translates to:
  /// **'ولي الأمر'**
  String get parentRoleLine;

  /// No description provided for @parentHomeTitle.
  ///
  /// In ar, this message translates to:
  /// **'أبناؤكم'**
  String get parentHomeTitle;

  /// No description provided for @parentMemorized.
  ///
  /// In ar, this message translates to:
  /// **'الحفظ'**
  String get parentMemorized;

  /// No description provided for @parentLastSession.
  ///
  /// In ar, this message translates to:
  /// **'آخر حصة'**
  String get parentLastSession;

  /// No description provided for @parentLastNew.
  ///
  /// In ar, this message translates to:
  /// **'آخر حفظ'**
  String get parentLastNew;

  /// No description provided for @parentAttendance.
  ///
  /// In ar, this message translates to:
  /// **'الحضور'**
  String get parentAttendance;

  /// No description provided for @parentLatestNotifications.
  ///
  /// In ar, this message translates to:
  /// **'آخر الإشعارات'**
  String get parentLatestNotifications;

  /// No description provided for @noChildrenTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد أبناء مرتبطون بحسابك'**
  String get noChildrenTitle;

  /// No description provided for @noChildrenHint.
  ///
  /// In ar, this message translates to:
  /// **'يربط المعلّم حسابك بأبنائك، فيظهرون هنا.'**
  String get noChildrenHint;

  /// No description provided for @recordSessionFab.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل حصة'**
  String get recordSessionFab;

  /// No description provided for @recordPickClass.
  ///
  /// In ar, this message translates to:
  /// **'اختر الحلقة'**
  String get recordPickClass;

  /// No description provided for @followUpOther.
  ///
  /// In ar, this message translates to:
  /// **'يحتاج متابعة'**
  String get followUpOther;

  /// No description provided for @followUpPillOther.
  ///
  /// In ar, this message translates to:
  /// **'متابعة'**
  String get followUpPillOther;

  /// No description provided for @childCardPlace.
  ///
  /// In ar, this message translates to:
  /// **'{institution} · {className} · {riwaya}'**
  String childCardPlace(String institution, String className, String riwaya);

  /// No description provided for @childCardPlaceNoClass.
  ///
  /// In ar, this message translates to:
  /// **'{institution} · {riwaya}'**
  String childCardPlaceNoClass(String institution, String riwaya);

  /// No description provided for @tabHome.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get tabHome;

  /// No description provided for @tabClasses.
  ///
  /// In ar, this message translates to:
  /// **'الحلقات'**
  String get tabClasses;

  /// No description provided for @tabMembers.
  ///
  /// In ar, this message translates to:
  /// **'الأعضاء'**
  String get tabMembers;

  /// No description provided for @tabNotifications.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get tabNotifications;

  /// No description provided for @tabMore.
  ///
  /// In ar, this message translates to:
  /// **'المزيد'**
  String get tabMore;

  /// No description provided for @moreTitle.
  ///
  /// In ar, this message translates to:
  /// **'المزيد'**
  String get moreTitle;

  /// No description provided for @morePrayerTimesHint.
  ///
  /// In ar, this message translates to:
  /// **'الولاية وتصحيح الأوقات'**
  String get morePrayerTimesHint;

  /// No description provided for @saveWithCount.
  ///
  /// In ar, this message translates to:
  /// **'حفظ الحصة · {done} من {total}'**
  String saveWithCount(int done, int total);

  /// No description provided for @recordSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'{className} · {day}'**
  String recordSubtitle(String className, String day);

  /// No description provided for @recordSuggested.
  ///
  /// In ar, this message translates to:
  /// **'مقترح: {label}'**
  String recordSuggested(String label);

  /// No description provided for @recordFilterAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل {n}'**
  String recordFilterAll(int n);

  /// No description provided for @recordFilterPending.
  ///
  /// In ar, this message translates to:
  /// **'لم يُسجَّل {n}'**
  String recordFilterPending(int n);

  /// No description provided for @recordFilterAbsent.
  ///
  /// In ar, this message translates to:
  /// **'غائبون {n}'**
  String recordFilterAbsent(int n);

  /// No description provided for @recordFilterEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا أحد في هذا التصنيف'**
  String get recordFilterEmpty;

  /// No description provided for @progressTotal.
  ///
  /// In ar, this message translates to:
  /// **'الحفظ الكلي'**
  String get progressTotal;

  /// No description provided for @recentSessions.
  ///
  /// In ar, this message translates to:
  /// **'آخر الحصص'**
  String get recentSessions;

  /// No description provided for @classAverageMemorized.
  ///
  /// In ar, this message translates to:
  /// **'متوسط الحفظ'**
  String get classAverageMemorized;

  /// No description provided for @classAttendance30.
  ///
  /// In ar, this message translates to:
  /// **'الحضور (30 يومًا)'**
  String get classAttendance30;

  /// No description provided for @hizbCount.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =0{0 حزب} =1{حزب واحد} =2{حزبان} few{{n} أحزاب} many{{n} حزبًا} other{{n} حزب}}'**
  String hizbCount(int n);

  /// No description provided for @hizbCountDecimal.
  ///
  /// In ar, this message translates to:
  /// **'{count} حزب'**
  String hizbCountDecimal(String count);

  /// No description provided for @classTabStudents.
  ///
  /// In ar, this message translates to:
  /// **'الطلاب'**
  String get classTabStudents;

  /// No description provided for @classTabSessions.
  ///
  /// In ar, this message translates to:
  /// **'الحصص'**
  String get classTabSessions;

  /// No description provided for @classSessionLine.
  ///
  /// In ar, this message translates to:
  /// **'{date} · {subject}'**
  String classSessionLine(String date, String subject);

  /// No description provided for @classSessionPresent.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =0{لا حاضرين} =1{حاضر واحد} =2{حاضران} few{{n} حاضرين} many{{n} حاضرًا} other{{n} حاضر}}'**
  String classSessionPresent(int n);

  /// No description provided for @classSessionsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا حصص في آخر 30 يومًا'**
  String get classSessionsEmpty;

  /// No description provided for @classesEmptyCreate.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء حلقة'**
  String get classesEmptyCreate;

  /// No description provided for @studentsEmptyAdd.
  ///
  /// In ar, this message translates to:
  /// **'إضافة طالب'**
  String get studentsEmptyAdd;

  /// No description provided for @languageLabel.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get languageLabel;

  /// This language, named in itself: the language picker lists every ARB by it
  ///
  /// In ar, this message translates to:
  /// **'العربية'**
  String get languageName;

  /// No description provided for @themeLabel.
  ///
  /// In ar, this message translates to:
  /// **'المظهر'**
  String get themeLabel;

  /// No description provided for @themeSystem.
  ///
  /// In ar, this message translates to:
  /// **'حسب الهاتف'**
  String get themeSystem;

  /// No description provided for @themeDay.
  ///
  /// In ar, this message translates to:
  /// **'نهاري'**
  String get themeDay;

  /// No description provided for @themeNight.
  ///
  /// In ar, this message translates to:
  /// **'ليلي'**
  String get themeNight;

  /// No description provided for @rangeSurah.
  ///
  /// In ar, this message translates to:
  /// **'سورة {name}'**
  String rangeSurah(String name);

  /// No description provided for @rangeJuz.
  ///
  /// In ar, this message translates to:
  /// **'الجزء {n}'**
  String rangeJuz(String n);

  /// No description provided for @rangeHizb.
  ///
  /// In ar, this message translates to:
  /// **'الحزب {n}'**
  String rangeHizb(String n);

  /// No description provided for @rangeThumn.
  ///
  /// In ar, this message translates to:
  /// **'الثمن {n}'**
  String rangeThumn(String n);

  /// No description provided for @rangeRub.
  ///
  /// In ar, this message translates to:
  /// **'الربع {n}'**
  String rangeRub(String n);

  /// No description provided for @listSeparator.
  ///
  /// In ar, this message translates to:
  /// **'، '**
  String get listSeparator;

  /// No description provided for @prayerFajr.
  ///
  /// In ar, this message translates to:
  /// **'الفجر'**
  String get prayerFajr;

  /// No description provided for @prayerDhuhr.
  ///
  /// In ar, this message translates to:
  /// **'الظهر'**
  String get prayerDhuhr;

  /// No description provided for @prayerAsr.
  ///
  /// In ar, this message translates to:
  /// **'العصر'**
  String get prayerAsr;

  /// No description provided for @prayerMaghrib.
  ///
  /// In ar, this message translates to:
  /// **'المغرب'**
  String get prayerMaghrib;

  /// No description provided for @prayerIsha.
  ///
  /// In ar, this message translates to:
  /// **'العشاء'**
  String get prayerIsha;

  /// No description provided for @slotPrayer.
  ///
  /// In ar, this message translates to:
  /// **'بعد {start}'**
  String slotPrayer(String start);

  /// No description provided for @slotPrayerToPrayer.
  ///
  /// In ar, this message translates to:
  /// **'من بعد {start} إلى {end}'**
  String slotPrayerToPrayer(String start, String end);

  /// No description provided for @slotPrayerToClock.
  ///
  /// In ar, this message translates to:
  /// **'من بعد {start} إلى {end}'**
  String slotPrayerToClock(String start, String end);

  /// No description provided for @slotClock.
  ///
  /// In ar, this message translates to:
  /// **'{start}'**
  String slotClock(String start);

  /// No description provided for @slotClockToClock.
  ///
  /// In ar, this message translates to:
  /// **'من {start} إلى {end}'**
  String slotClockToClock(String start, String end);

  /// No description provided for @slotClockToPrayer.
  ///
  /// In ar, this message translates to:
  /// **'من {start} إلى {end}'**
  String slotClockToPrayer(String start, String end);

  /// No description provided for @slotHoursRange.
  ///
  /// In ar, this message translates to:
  /// **'{start} – {end}'**
  String slotHoursRange(String start, String end);

  /// No description provided for @slotSummaryPrayerHour.
  ///
  /// In ar, this message translates to:
  /// **'{day} بعد {start} ({hour})'**
  String slotSummaryPrayerHour(String day, String start, String hour);

  /// No description provided for @slotSummaryPrayerHourToPrayer.
  ///
  /// In ar, this message translates to:
  /// **'{day} بعد {start} ({hour}) إلى {end}'**
  String slotSummaryPrayerHourToPrayer(
    String day,
    String start,
    String hour,
    String end,
  );

  /// No description provided for @slotSummaryPrayerHourToClock.
  ///
  /// In ar, this message translates to:
  /// **'{day} بعد {start} ({hour}) إلى {end}'**
  String slotSummaryPrayerHourToClock(
    String day,
    String start,
    String hour,
    String end,
  );

  /// No description provided for @slotSummaryPrayer.
  ///
  /// In ar, this message translates to:
  /// **'{day} بعد {start}'**
  String slotSummaryPrayer(String day, String start);

  /// No description provided for @slotSummaryPrayerToPrayer.
  ///
  /// In ar, this message translates to:
  /// **'{day} بعد {start} إلى {end}'**
  String slotSummaryPrayerToPrayer(String day, String start, String end);

  /// No description provided for @slotSummaryPrayerToClock.
  ///
  /// In ar, this message translates to:
  /// **'{day} بعد {start} إلى {end}'**
  String slotSummaryPrayerToClock(String day, String start, String end);

  /// No description provided for @slotSummaryClock.
  ///
  /// In ar, this message translates to:
  /// **'{day} {start}'**
  String slotSummaryClock(String day, String start);

  /// No description provided for @slotSummaryClockToPrayer.
  ///
  /// In ar, this message translates to:
  /// **'{day} من {start} إلى {end}'**
  String slotSummaryClockToPrayer(String day, String start, String end);

  /// No description provided for @slotSummaryClockToClock.
  ///
  /// In ar, this message translates to:
  /// **'{day} من {start} إلى {end}'**
  String slotSummaryClockToClock(String day, String start, String end);

  /// No description provided for @homeSlotMore.
  ///
  /// In ar, this message translates to:
  /// **'{line} · {count}'**
  String homeSlotMore(String line, String count);

  /// No description provided for @parentNextClass.
  ///
  /// In ar, this message translates to:
  /// **'الحلقة القادمة: {slot}'**
  String parentNextClass(String slot);

  /// No description provided for @homeKpiNoClassesToday.
  ///
  /// In ar, this message translates to:
  /// **'لا حلقات اليوم'**
  String get homeKpiNoClassesToday;

  /// No description provided for @scheduleTitle.
  ///
  /// In ar, this message translates to:
  /// **'مواعيد الحلقة'**
  String get scheduleTitle;

  /// No description provided for @scheduleEdit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل'**
  String get scheduleEdit;

  /// No description provided for @scheduleNone.
  ///
  /// In ar, this message translates to:
  /// **'لم تُحدَّد المواعيد'**
  String get scheduleNone;

  /// No description provided for @scheduleAdd.
  ///
  /// In ar, this message translates to:
  /// **'إضافة'**
  String get scheduleAdd;

  /// No description provided for @scheduleNeedsWilaya.
  ///
  /// In ar, this message translates to:
  /// **'حدِّد الولاية لعرض أوقات الصلاة'**
  String get scheduleNeedsWilaya;

  /// No description provided for @scheduleAddSlot.
  ///
  /// In ar, this message translates to:
  /// **'إضافة موعد'**
  String get scheduleAddSlot;

  /// No description provided for @scheduleRemoveSlot.
  ///
  /// In ar, this message translates to:
  /// **'حذف الموعد {n}'**
  String scheduleRemoveSlot(int n);

  /// No description provided for @scheduleMax.
  ///
  /// In ar, this message translates to:
  /// **'الحد الأقصى 14 موعدًا'**
  String get scheduleMax;

  /// No description provided for @slotDay.
  ///
  /// In ar, this message translates to:
  /// **'يوم الأسبوع'**
  String get slotDay;

  /// No description provided for @slotStart.
  ///
  /// In ar, this message translates to:
  /// **'البداية'**
  String get slotStart;

  /// No description provided for @slotEnd.
  ///
  /// In ar, this message translates to:
  /// **'النهاية'**
  String get slotEnd;

  /// No description provided for @slotNoEnd.
  ///
  /// In ar, this message translates to:
  /// **'بدون نهاية'**
  String get slotNoEnd;

  /// No description provided for @slotClearEnd.
  ///
  /// In ar, this message translates to:
  /// **'مسح النهاية'**
  String get slotClearEnd;

  /// No description provided for @slotClockChoice.
  ///
  /// In ar, this message translates to:
  /// **'ساعة محدَّدة'**
  String get slotClockChoice;

  /// No description provided for @slotErrOrder.
  ///
  /// In ar, this message translates to:
  /// **'يجب أن تكون النهاية بعد البداية'**
  String get slotErrOrder;

  /// No description provided for @slotErrDuplicate.
  ///
  /// In ar, this message translates to:
  /// **'هذا الموعد مكرَّر'**
  String get slotErrDuplicate;

  /// No description provided for @scheduleUnsavedBody.
  ///
  /// In ar, this message translates to:
  /// **'لم تحفظ تعديلاتك على المواعيد. هل تريد تركها؟'**
  String get scheduleUnsavedBody;

  /// No description provided for @scheduleUnsavedStay.
  ///
  /// In ar, this message translates to:
  /// **'متابعة التعديل'**
  String get scheduleUnsavedStay;

  /// No description provided for @prayerSettingsTitle.
  ///
  /// In ar, this message translates to:
  /// **'أوقات الصلاة'**
  String get prayerSettingsTitle;

  /// No description provided for @prayerSettingsHint.
  ///
  /// In ar, this message translates to:
  /// **'تُحسب الأوقات حسب الولاية وتظهر بجانب مواعيد الحلقات.'**
  String get prayerSettingsHint;

  /// No description provided for @prayerSettingsSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ أوقات الصلاة'**
  String get prayerSettingsSaved;

  /// No description provided for @prayerSettingsSave.
  ///
  /// In ar, this message translates to:
  /// **'حفظ أوقات الصلاة'**
  String get prayerSettingsSave;

  /// No description provided for @wilayaLabel.
  ///
  /// In ar, this message translates to:
  /// **'الولاية'**
  String get wilayaLabel;

  /// No description provided for @wilayaNone.
  ///
  /// In ar, this message translates to:
  /// **'غير محدَّدة'**
  String get wilayaNone;

  /// No description provided for @wilayaClear.
  ///
  /// In ar, this message translates to:
  /// **'مسح الولاية'**
  String get wilayaClear;

  /// No description provided for @wilayaSearch.
  ///
  /// In ar, this message translates to:
  /// **'ابحث بالاسم أو الرقم'**
  String get wilayaSearch;

  /// No description provided for @wilayaNoMatch.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد ولاية مطابقة'**
  String get wilayaNoMatch;

  /// No description provided for @wilayaCredit.
  ///
  /// In ar, this message translates to:
  /// **'بيانات المواقع: © مساهمو OpenStreetMap'**
  String get wilayaCredit;

  /// No description provided for @correctionsTitle.
  ///
  /// In ar, this message translates to:
  /// **'تصحيح الأوقات'**
  String get correctionsTitle;

  /// No description provided for @correctionsHint.
  ///
  /// In ar, this message translates to:
  /// **'قدِّم كل صلاة أو أخِّرها حتى 15 دقيقة لتطابق توقيت المسجد.'**
  String get correctionsHint;

  /// No description provided for @correctionEarlier.
  ///
  /// In ar, this message translates to:
  /// **'تقديم {prayer} دقيقة واحدة'**
  String correctionEarlier(String prayer);

  /// No description provided for @correctionLater.
  ///
  /// In ar, this message translates to:
  /// **'تأخير {prayer} دقيقة واحدة'**
  String correctionLater(String prayer);

  /// No description provided for @correctionMinutes.
  ///
  /// In ar, this message translates to:
  /// **'{value} د'**
  String correctionMinutes(String value);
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
    'that was used.',
  );
}
