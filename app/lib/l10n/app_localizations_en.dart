// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Hifz Follow-up';

  @override
  String get appTagline => 'For Quran memorization classes';

  @override
  String get loading => 'Loading';

  @override
  String get retry => 'Try again';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get registerTitle => 'Create account';

  @override
  String get forgotTitle => 'Forgot password';

  @override
  String get resetPasswordTitle => 'Reset password';

  @override
  String get verifyEmailTitle => 'Confirm email';

  @override
  String get invitationTitle => 'Invitation';

  @override
  String get institutionsTitle => 'Institutions';

  @override
  String get classesTitle => 'Classes';

  @override
  String get classTitle => 'Class';

  @override
  String get recordTitle => 'Record session';

  @override
  String get overviewTitle => 'Overview';

  @override
  String get studentTitle => 'Student';

  @override
  String get membersTitle => 'Members';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get displayNameLabel => 'Name';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get loginAction => 'Sign in';

  @override
  String get registerAction => 'Create account';

  @override
  String get noAccountPrompt => 'No account yet?';

  @override
  String get haveAccountPrompt => 'Already have an account?';

  @override
  String get forgotLink => 'Forgot your password?';

  @override
  String get signInWithGoogle => 'Continue with Google';

  @override
  String get googleFailed => 'Could not sign in with Google';

  @override
  String get orDivider => 'or';

  @override
  String get requiredField => 'This field is required';

  @override
  String get invalidValue => 'Invalid value';

  @override
  String get invalidEmail => 'Invalid email address';

  @override
  String get passwordTooShort => 'Password must be at least 8 characters';

  @override
  String get passwordTooLong => 'Password is too long';

  @override
  String get invalidCredentials => 'Incorrect email or password';

  @override
  String get emailAlreadyRegistered => 'This email is already registered';

  @override
  String get networkError =>
      'Could not reach the server. Check your internet connection and try again.';

  @override
  String get genericError => 'Something went wrong. Try again.';

  @override
  String get forgotIntro =>
      'Enter your email and we will send you a link to reset your password.';

  @override
  String get forgotSend => 'Send link';

  @override
  String get forgotSent =>
      'If this email is registered with us, we have sent it a password reset link.';

  @override
  String get backToLogin => 'Back to sign in';

  @override
  String get newPasswordLabel => 'New password';

  @override
  String get resetAction => 'Set password';

  @override
  String get resetDone => 'Your password was changed. You can sign in now.';

  @override
  String get resetInvalidToken => 'This reset link is invalid or has expired';

  @override
  String get verifyInProgress => 'Confirming your email…';

  @override
  String get verifyDone => 'Your email is confirmed';

  @override
  String get verifyFailed =>
      'Could not confirm your email: the link is invalid or has expired';

  @override
  String get continueAction => 'Continue';

  @override
  String get invitationInvalid => 'This invitation is invalid or has expired';

  @override
  String invitationFor(String institution) {
    return 'Invitation to join $institution';
  }

  @override
  String invitationRoleLine(String role) {
    return 'Role: $role';
  }

  @override
  String invitationEmailLine(String email) {
    return 'Invitation sent to $email';
  }

  @override
  String get roleAdmin => 'Admin';

  @override
  String get roleTeacher => 'Teacher';

  @override
  String get invitationSignIn => 'Sign in to accept';

  @override
  String get invitationRegister => 'Create an account to accept';

  @override
  String get invitationAccept => 'Accept invitation';

  @override
  String get invitationEmailMismatch =>
      'This invitation was sent to another email address. Sign in with the address that received it.';

  @override
  String get logout => 'Sign out';

  @override
  String get menuTooltip => 'Menu';

  @override
  String get switchInstitution => 'Switch institution';

  @override
  String get offlineTitle => 'No connection';

  @override
  String get offlineBody =>
      'No connection — we will try again automatically when the network is back. What was recorded on this device is saved.';

  @override
  String get tooManyRequests =>
      'Too many attempts. Try again in a little while.';

  @override
  String get offlineRetry => 'Try again now';

  @override
  String get institutionsEmpty =>
      'You do not belong to any institution yet. Create one, or ask an admin for an invitation.';

  @override
  String get createInstitution => 'Create institution';

  @override
  String get createInstitutionTitle => 'New institution';

  @override
  String get institutionSettings => 'Institution settings';

  @override
  String get institutionMembers => 'Members and invitations';

  @override
  String get institutionNameLabel => 'Institution name';

  @override
  String get institutionKindLabel => 'Institution type';

  @override
  String get kindMosque => 'Mosque';

  @override
  String get kindSchool => 'School';

  @override
  String get kindOther => 'Other';

  @override
  String get cityLabel => 'City (optional)';

  @override
  String get defaultRiwayaLabel => 'Default riwaya';

  @override
  String get riwayaWarsh => 'Warsh';

  @override
  String get riwayaHafs => 'Hafs';

  @override
  String get revisionIntervalLabel => 'Revision interval (days)';

  @override
  String get revisionIntervalInvalid => 'Enter a whole number from 1 to 365';

  @override
  String get nameTooLong => 'Name is too long (200 characters at most)';

  @override
  String get settingsSaved => 'Settings saved';

  @override
  String get notAllowed => 'You do not have permission to view this page';

  @override
  String get forbiddenError => 'You do not have permission to do this';

  @override
  String get errLastAdmin =>
      'The institution must keep at least one active admin';

  @override
  String get errRiwayaLockEntries =>
      'The default riwaya cannot be changed because students who use it have memorization records';

  @override
  String get errRiwayaLockTarget =>
      'The default riwaya cannot be changed because students who use it have a target range';

  @override
  String get errAlreadyMember =>
      'This person is already a member of the institution with this role';

  @override
  String get membersSection => 'Members';

  @override
  String get membersEmpty => 'No members';

  @override
  String get statusActive => 'Active';

  @override
  String get statusDisabled => 'Disabled';

  @override
  String get memberEditTitle => 'Edit member';

  @override
  String get memberRolesLabel => 'Roles';

  @override
  String get memberActiveLabel => 'Member is active';

  @override
  String get memberNeedsRole => 'Choose at least one role';

  @override
  String get invitationsSection => 'Pending invitations';

  @override
  String get invitationsEmpty => 'No pending invitations';

  @override
  String get inviteTitle => 'Invite a new member';

  @override
  String get inviteRoleLabel => 'Role';

  @override
  String get inviteSend => 'Send invitation';

  @override
  String get inviteSent => 'Invitation sent';

  @override
  String get revokeInvitation => 'Cancel invitation';

  @override
  String get revokeConfirmTitle => 'Cancel invitation?';

  @override
  String revokeConfirmBody(String email) {
    return 'The invitation sent to $email will be cancelled.';
  }

  @override
  String get revokeConfirmYes => 'Yes, cancel it';

  @override
  String get revokeConfirmNo => 'Keep it';

  @override
  String get rangePickerTitle => 'Choose range';

  @override
  String get rangeTabUnits => 'By units';

  @override
  String get rangeTabCustom => 'Custom';

  @override
  String get rangeStartLabel => 'Start';

  @override
  String get rangeEndLabel => 'End';

  @override
  String get rangeExtendStart => 'Extend the start by one unit';

  @override
  String get rangeShrinkStart => 'Shorten the start by one unit';

  @override
  String get rangeExtendEnd => 'Extend the end by one unit';

  @override
  String get rangeShrinkEnd => 'Shorten the end by one unit';

  @override
  String get rangeConfirm => 'Confirm';

  @override
  String get surahLabel => 'Surah';

  @override
  String get ayahLabel => 'Ayah';

  @override
  String get ayahInvalid => 'Invalid ayah number';

  @override
  String get quranLoadFailed =>
      'Could not load the Quran data. Check your connection and try again.';

  @override
  String get classesEmpty => 'No classes yet';

  @override
  String get newClass => 'New class';

  @override
  String get renameClass => 'Rename class';

  @override
  String get assignTeachers => 'Assign teachers';

  @override
  String get archiveClass => 'Archive class';

  @override
  String get classNameLabel => 'Class name';

  @override
  String classStudentCount(int count) {
    return 'Students: $count';
  }

  @override
  String get recordAction => 'Record session';

  @override
  String get overviewAction => 'Overview';

  @override
  String get archiveClassTitle => 'Archive class?';

  @override
  String archiveClassBody(String name) {
    return 'The class “$name” will be hidden from the list.';
  }

  @override
  String get archiveClassYes => 'Yes, archive';

  @override
  String get teachersTitle => 'Class teachers';

  @override
  String get noTeachers => 'The institution has no active teachers';

  @override
  String get errClassHasStudents =>
      'A class that still has students cannot be archived. Move the students first.';

  @override
  String get errClassArchived => 'This class is archived';

  @override
  String get errClassNameTaken => 'A class with this name already exists';

  @override
  String get errNotTeacher => 'This user is not a teacher at the institution';

  @override
  String get studentsEmpty => 'No students in this class';

  @override
  String get newStudent => 'New student';

  @override
  String get editStudent => 'Edit student details';

  @override
  String get moveStudent => 'Move to another class';

  @override
  String get deactivateStudent => 'Deactivate student';

  @override
  String get setBaseline => 'Starting point';

  @override
  String get deactivateTitle => 'Deactivate student?';

  @override
  String deactivateBody(String name) {
    return 'The student “$name” will be deactivated. Their records are kept.';
  }

  @override
  String get deactivateYes => 'Yes, deactivate';

  @override
  String get errAlreadyInClass => 'The student is already in this class';

  @override
  String get errFutureDate => 'A future date cannot be chosen';

  @override
  String get errBeforeEnrollment =>
      'The date is before the student joined their current class';

  @override
  String get errStudentInactive => 'The student is inactive';

  @override
  String get errRiwayaLockedEntries =>
      'The riwaya cannot be changed once this student has memorization records';

  @override
  String get errInvalidTarget => 'Invalid target range';

  @override
  String get errBaselineForbidden =>
      'Only an admin or a teacher of the student’s class can change the starting point';

  @override
  String get studentNewTitle => 'New student';

  @override
  String get studentEditTitle => 'Edit student';

  @override
  String get firstNameLabel => 'First name';

  @override
  String get lastNameLabel => 'Last name';

  @override
  String get genderLabel => 'Gender';

  @override
  String get genderMale => 'Male';

  @override
  String get genderFemale => 'Female';

  @override
  String get birthDateLabel => 'Date of birth (optional)';

  @override
  String get clearField => 'Clear';

  @override
  String get riwayaLabel => 'Riwaya';

  @override
  String riwayaInstitutionDefault(String riwaya) {
    return 'Institution default ($riwaya)';
  }

  @override
  String get directionLabel => 'Memorization direction';

  @override
  String get directionBackward => 'From An-Naas to Al-Faatiha';

  @override
  String get directionForward => 'From Al-Faatiha to An-Naas';

  @override
  String get trackingUnitLabel => 'Tracking unit';

  @override
  String get unitSurah => 'Surah';

  @override
  String get unitJuz => 'Juz';

  @override
  String get unitHizb => 'Hizb';

  @override
  String get unitThumn => 'Thumn';

  @override
  String get unitRub => 'Rub';

  @override
  String get unitCustom => 'Custom';

  @override
  String get targetRangeLabel => 'Target range (optional)';

  @override
  String get targetRangeNone => 'No target range';

  @override
  String get targetRangePick => 'Choose range';

  @override
  String get moveTitle => 'Move student';

  @override
  String get moveClassLabel => 'New class';

  @override
  String get moveDateLabel => 'Move date';

  @override
  String get moveNoClasses => 'No other classes available';

  @override
  String get moveConfirm => 'Move';

  @override
  String get baselineTitle => 'Starting point';

  @override
  String get baselineReplaceNote =>
      'Saving replaces the previous starting point completely.';

  @override
  String get baselineAddRange => 'Add range';

  @override
  String get baselineDateLabel => 'Starting point date';

  @override
  String get baselineEmpty => 'No ranges added yet';

  @override
  String get removeRange => 'Remove range';

  @override
  String get clearBaseline => 'Clear starting point';

  @override
  String get clearBaselineTitle => 'Clear starting point?';

  @override
  String get clearBaselineBody =>
      'The starting point recorded for this student will be deleted. This cannot be undone.';

  @override
  String get clearBaselineYes => 'Yes, clear';

  @override
  String get outboxBadgeTooltip => 'Sessions waiting to be sent';

  @override
  String get outboxBadgeFailedTooltip => 'Some sessions could not be sent';

  @override
  String get outboxSheetTitle => 'Unsent sessions';

  @override
  String get outboxPendingSection => 'Waiting to be sent';

  @override
  String get outboxFailedSection => 'Could not be sent';

  @override
  String get outboxSending => 'Sending…';

  @override
  String get outboxWaiting =>
      'Will be sent automatically when there is a connection';

  @override
  String get outboxEmpty => 'All sessions have been sent.';

  @override
  String outboxUntitled(String time) {
    return 'Session saved at $time';
  }

  @override
  String get outboxDiscard => 'Delete';

  @override
  String get outboxDiscardTitle => 'Delete unsent session?';

  @override
  String get outboxDiscardBody =>
      'This session has not reached the server. What was recorded in it will be lost for good.';

  @override
  String get outboxDiscardYes => 'Yes, delete';

  @override
  String get outboxErrorGone =>
      'An admin deleted this session from the server, so the changes were not saved.';

  @override
  String get outboxErrorInvalid =>
      'The server rejected this session because its data is invalid.';

  @override
  String get outboxErrorForbidden =>
      'You do not have permission to record this session.';

  @override
  String get outboxErrorNotFound =>
      'The class or one of the students is no longer on the server.';

  @override
  String get outboxErrorConflict =>
      'This session conflicts with data saved on the server.';

  @override
  String outboxUnreadable(int count) {
    return 'Some sessions saved on this device could not be read ($count), so they will not be sent. They are kept and were not deleted.';
  }

  @override
  String get outboxReadFailed =>
      'The sessions saved on this device could not be read. Some may not have been sent.';

  @override
  String get logoutUnsentTitle => 'Sessions not sent yet';

  @override
  String logoutUnsentBody(int count) {
    return 'You have sessions that have not been sent to the server ($count). If you sign out they stay on this device and are sent only when you sign in here again.';
  }

  @override
  String get logoutUnknownTitle => 'Could not check for unsent sessions';

  @override
  String get logoutUnknownBody =>
      'We could not tell whether you have sessions that have not been sent to the server. If you sign out, any that remain stay on this device and are sent only when you sign in here again.';

  @override
  String get logoutAnyway => 'Sign out anyway';

  @override
  String get recordNew => 'New';

  @override
  String get recordRevision => 'Revision';

  @override
  String get recordAddRevision => 'Revision';

  @override
  String recordAddRevisionFor(String name) {
    return 'Add a revision for $name';
  }

  @override
  String get recordRemoveRevision => 'Remove revision';

  @override
  String get recordNoRange => '—';

  @override
  String recordPickRangeFor(String kind, String name) {
    return 'Choose a range ($kind) for $name';
  }

  @override
  String get attendancePresent => 'Present';

  @override
  String get attendanceAbsent => 'Absent';

  @override
  String get attendanceLate => 'Late';

  @override
  String get attendanceExcused => 'Excused';

  @override
  String recordAttendanceFor(String name, String state) {
    return '$name: $state. Tap to change';
  }

  @override
  String recordRatingFor(String level, String name) {
    return '$level for $name';
  }

  @override
  String recordRevisionRatingFor(String level, String name) {
    return '$level for $name’s revision';
  }

  @override
  String get recordNote => 'Note';

  @override
  String recordNoteFor(String name) {
    return 'Note about $name';
  }

  @override
  String recordNotesTitle(String name) {
    return 'Notes about $name';
  }

  @override
  String get recordMistakesNote => 'Mistakes (the parent will see them later)';

  @override
  String recordMistakesFor(String kind, String name) {
    return 'Mistakes ($kind) — $name';
  }

  @override
  String get recordTeacherNote => 'Teacher’s note (the parent will see it)';

  @override
  String get recordPrivateNote => 'Private note (admins and teachers only)';

  @override
  String get recordSessionNote => 'Session note';

  @override
  String get recordSessionNoteHint => 'A general note about the whole session';

  @override
  String get recordSaved => 'Saved — will be sent automatically';

  @override
  String get recordSaveFailed =>
      'Could not save on this device, so the session was not saved. Try again.';

  @override
  String get recordSaveSignedOut =>
      'You have been signed out, so the session was not saved. Sign in, then save again.';

  @override
  String get recordExistingBanner => 'There is already a session for this day';

  @override
  String get recordOpenExisting => 'Open';

  @override
  String get recordOpenFailed =>
      'Could not open the earlier session. Try again.';

  @override
  String get recordUnsavedTitle => 'Unsaved changes';

  @override
  String get recordUnsavedBody =>
      'You have not saved your changes to this session. Do you want to leave it?';

  @override
  String get recordUnsavedDiscard => 'Discard changes';

  @override
  String get recordUnsavedStay => 'Keep recording';

  @override
  String get recordForbidden =>
      'Only an admin or a teacher of this class can record its sessions.';

  @override
  String get recordNoStudents =>
      'There were no students in this class on this date.';

  @override
  String get recordSubject => 'Subject';

  @override
  String get recordDate => 'Date';

  @override
  String recordHeader(String className, String subject, String date) {
    return '$className • $subject • $date';
  }

  @override
  String get recordStructureUnavailable =>
      'Could not load the Quran data for this riwaya, so the range cannot be changed now. Check your connection and try again later.';

  @override
  String recordDroppedStudents(int count) {
    return 'Students removed because they are no longer in this class: $count';
  }

  @override
  String get progressPercentLabel => 'Memorized';

  @override
  String get progressTargetLabel => 'Target';

  @override
  String get progressReached => 'Reached';

  @override
  String get progressNext => 'Next';

  @override
  String get progressNothingYet => 'Nothing yet';

  @override
  String get hizbMapTitle => 'Hizb map';

  @override
  String hizbCellLabel(int n) {
    return 'Hizb $n';
  }

  @override
  String percentValue(String value) {
    return '$value%';
  }

  @override
  String hizbCellSemantics(String cell, String percent) {
    return '$cell, $percent';
  }

  @override
  String hizbCellSemanticsRevision(String cell, String percent, String note) {
    return '$cell, $percent, $note';
  }

  @override
  String hizbInfo(int n, String percent) {
    return 'Hizb $n — $percent memorized';
  }

  @override
  String get hizbNeedsRevisionNote => 'needs revision';

  @override
  String get legendMemorized => 'Memorized';

  @override
  String get legendPartial => 'Partly memorized';

  @override
  String get legendNone => 'Not memorized';

  @override
  String get legendRevision => 'Needs revision';

  @override
  String get revisionTitle => 'To revise';

  @override
  String get revisionEmpty => 'Nothing needs revision';

  @override
  String revisionSince(String date) {
    return 'Since $date';
  }

  @override
  String get weakMarker => 'Weak';

  @override
  String get historyTitle => 'History';

  @override
  String get historyEmpty => 'No history yet';

  @override
  String get historyShowMore => 'Show more';

  @override
  String get kindNew => 'New';

  @override
  String get kindRevision => 'Revision';

  @override
  String get kindBaseline => 'Starting point';

  @override
  String noteMistakes(String note) {
    return 'Mistakes: $note';
  }

  @override
  String noteTeacher(String note) {
    return 'Note: $note';
  }

  @override
  String notePrivate(String note) {
    return 'Private note: $note';
  }

  @override
  String get staffOnly => 'Teachers only';

  @override
  String overviewStreakPresent(int n) {
    return 'Present in a row: $n';
  }

  @override
  String overviewStreakAbsent(int n) {
    return 'Absent in a row: $n';
  }

  @override
  String overviewRevisionCount(int n) {
    return 'Revision: $n';
  }

  @override
  String get overviewNoResult => 'No result yet';

  @override
  String get parentsTitle => 'Parents';

  @override
  String get parentsEmpty => 'No linked parents';

  @override
  String get parentAddTitle => 'Add parent';

  @override
  String get parentAddSubmit => 'Add';

  @override
  String get parentPending => 'Invitation pending';

  @override
  String parentExpires(String date) {
    return 'Expires on $date';
  }

  @override
  String get parentLinked => 'Parent linked';

  @override
  String parentInvited(String email) {
    return 'Invitation sent to $email';
  }

  @override
  String get parentRemoveTitle => 'Remove parent';

  @override
  String parentRemoveBody(String name) {
    return 'Remove $name? They will no longer see the student’s data';
  }

  @override
  String get parentRemoveYes => 'Remove';

  @override
  String get relationLabel => 'Relationship';

  @override
  String get relationRequired => 'Choose the relationship';

  @override
  String get relationFather => 'Father';

  @override
  String get relationMother => 'Mother';

  @override
  String get relationGuardian => 'Guardian';

  @override
  String get childrenTitle => 'My children';

  @override
  String get childrenEmpty => 'No children are linked to your account yet';

  @override
  String get myInstitutions => 'My institutions';

  @override
  String childPlace(String institution, String className) {
    return '$institution · $className';
  }

  @override
  String childReachedLine(String reached) {
    return 'Reached: $reached';
  }

  @override
  String get childUnlinked => 'You can no longer view this student';

  @override
  String get backToChildren => 'Back to my children';

  @override
  String invitationParentFor(String institution) {
    return 'Invitation to follow your children at $institution';
  }

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsMarkAllRead => 'Mark all as read';

  @override
  String get notificationsEmpty => 'No notifications yet';

  @override
  String get notificationsBadgeCapped => '99+';

  @override
  String notificationsBellLabel(int n) {
    return 'Notifications, $n unread';
  }

  @override
  String get dateToday => 'Today';

  @override
  String get dateYesterday => 'Yesterday';

  @override
  String get weekdayMonday => 'Monday';

  @override
  String get weekdayTuesday => 'Tuesday';

  @override
  String get weekdayWednesday => 'Wednesday';

  @override
  String get weekdayThursday => 'Thursday';

  @override
  String get weekdayFriday => 'Friday';

  @override
  String get weekdaySaturday => 'Saturday';

  @override
  String get weekdaySunday => 'Sunday';

  @override
  String countOf(int done, int total) {
    return '$done of $total';
  }

  @override
  String hizbOfTotal(String count, int total) {
    return '$count of $total hizb';
  }

  @override
  String get noValue => '—';

  @override
  String get seeAll => 'See all';

  @override
  String get monthJanuary => 'January';

  @override
  String get monthFebruary => 'February';

  @override
  String get monthMarch => 'March';

  @override
  String get monthApril => 'April';

  @override
  String get monthMay => 'May';

  @override
  String get monthJune => 'June';

  @override
  String get monthJuly => 'July';

  @override
  String get monthAugust => 'August';

  @override
  String get monthSeptember => 'September';

  @override
  String get monthOctober => 'October';

  @override
  String get monthNovember => 'November';

  @override
  String get monthDecember => 'December';

  @override
  String homeDayLine(String weekday, int day, String month) {
    return '$weekday $day $month';
  }

  @override
  String get homeActionFollowUp => 'Follow-up';

  @override
  String kpiDeltaUp(String value) {
    return 'up $value';
  }

  @override
  String kpiDeltaDown(String value) {
    return 'down $value';
  }

  @override
  String get homeKpiRecordedToday => 'Recorded today';

  @override
  String get homeKpiAttendance7d => 'Attendance (7 days)';

  @override
  String get homeKpiNewHizbMonth => 'New hizb (month)';

  @override
  String get homeFollowUp => 'Need follow-up';

  @override
  String get homeMyClasses => 'My classes';

  @override
  String homeClassStudents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students',
      one: '1 student',
      zero: 'No students',
    );
    return '$_temp0';
  }

  @override
  String homeClassLine(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students',
      one: '1 student',
      zero: 'No students',
    );
    return '$_temp0 · last: $date';
  }

  @override
  String get homeRecordedToday => 'Done today';

  @override
  String get homeNoSessionsYet => 'No sessions yet';

  @override
  String get homeNotRecordedToday => 'Not recorded today';

  @override
  String get followUpAbsentTwice => 'Absent for the last two sessions';

  @override
  String get followUpWeakRevision => 'Weak revision to repeat';

  @override
  String get followUpNoNewMemorization => 'Nothing new memorized for 14 days';

  @override
  String get followUpPillAbsent => 'Absence';

  @override
  String get followUpPillRevision => 'Revision';

  @override
  String get followUpPillMemorization => 'Memorization';

  @override
  String get followUpEmpty => 'Nobody needs follow-up now';

  @override
  String get teacherNoClasses => 'No classes assigned to you yet';

  @override
  String get teacherNoClassesHint =>
      'When an admin assigns you a class, it will appear here.';

  @override
  String adminRoleLine(String institution) {
    return '$institution · Admin';
  }

  @override
  String get adminOverviewTitle => 'Overview';

  @override
  String get adminKpiStudents => 'Students';

  @override
  String get adminKpiClasses => 'Classes';

  @override
  String get adminKpiSessionsWeek => 'Sessions this week';

  @override
  String get adminClassesSection => 'Classes';

  @override
  String get adminManage => 'Manage';

  @override
  String adminStaleDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'No sessions for $n days',
      one: 'No sessions for 1 day',
      zero: 'No sessions today',
    );
    return '$_temp0';
  }

  @override
  String get adminPendingTitle => 'Pending invitations';

  @override
  String adminPendingRow(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n invitations not accepted yet',
      one: '1 invitation not accepted yet',
      zero: 'No pending invitations',
    );
    return '$_temp0';
  }

  @override
  String get adminView => 'View';

  @override
  String get adminSummaryTitle => 'Institution summary';

  @override
  String adminSummaryStale(int n) {
    return 'Classes without recent sessions: $n';
  }

  @override
  String adminSummaryPending(int n) {
    return 'Invitations not accepted yet: $n';
  }

  @override
  String get parentRoleLine => 'Parent';

  @override
  String get parentHomeTitle => 'Your children';

  @override
  String get parentMemorized => 'Memorized';

  @override
  String get parentLastSession => 'Last session';

  @override
  String get parentLastNew => 'Last memorized';

  @override
  String get parentAttendance => 'Attendance';

  @override
  String get parentLatestNotifications => 'Latest notifications';

  @override
  String get noChildrenTitle => 'No children are linked to your account';

  @override
  String get noChildrenHint =>
      'The teacher links your account to your children, and they appear here.';

  @override
  String get recordSessionFab => 'Record session';

  @override
  String get recordPickClass => 'Choose class';

  @override
  String get followUpOther => 'Needs follow-up';

  @override
  String get followUpPillOther => 'Follow-up';

  @override
  String childCardPlace(String institution, String className, String riwaya) {
    return '$institution · $className · $riwaya';
  }

  @override
  String childCardPlaceNoClass(String institution, String riwaya) {
    return '$institution · $riwaya';
  }

  @override
  String get tabHome => 'Home';

  @override
  String get tabClasses => 'Classes';

  @override
  String get tabMembers => 'Members';

  @override
  String get tabNotifications => 'Notifications';

  @override
  String get tabMore => 'More';

  @override
  String get moreTitle => 'More';

  @override
  String get morePrayerTimesHint => 'Wilaya and time adjustments';

  @override
  String saveWithCount(int done, int total) {
    return 'Save session · $done of $total';
  }

  @override
  String recordSubtitle(String className, String day) {
    return '$className · $day';
  }

  @override
  String recordSuggested(String label) {
    return 'Next: $label';
  }

  @override
  String recordFilterAll(int n) {
    return 'All $n';
  }

  @override
  String recordFilterPending(int n) {
    return 'Not recorded $n';
  }

  @override
  String recordFilterAbsent(int n) {
    return 'Absent $n';
  }

  @override
  String get recordFilterEmpty => 'Nobody in this group';

  @override
  String get progressTotal => 'Total memorized';

  @override
  String get recentSessions => 'Recent sessions';

  @override
  String get classAverageMemorized => 'Average memorized';

  @override
  String get classAttendance30 => 'Attendance (30 days)';

  @override
  String hizbCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n hizb',
    );
    return '$_temp0';
  }

  @override
  String hizbCountDecimal(String count) {
    return '$count hizb';
  }

  @override
  String get classTabStudents => 'Students';

  @override
  String get classTabSessions => 'Sessions';

  @override
  String classSessionLine(String date, String subject) {
    return '$date · $subject';
  }

  @override
  String classSessionPresent(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n present',
      zero: 'Nobody present',
    );
    return '$_temp0';
  }

  @override
  String get classSessionsEmpty => 'No sessions in the last 30 days';

  @override
  String get classesEmptyCreate => 'Create class';

  @override
  String get studentsEmptyAdd => 'Add student';

  @override
  String get languageLabel => 'Language';

  @override
  String get languageName => 'English';

  @override
  String get themeLabel => 'Appearance';

  @override
  String get themeSystem => 'Follow phone';

  @override
  String get themeDay => 'Day';

  @override
  String get themeNight => 'Night';

  @override
  String rangeSurah(String name) {
    return 'Surah $name';
  }

  @override
  String rangeJuz(String n) {
    return 'Juz $n';
  }

  @override
  String rangeHizb(String n) {
    return 'Hizb $n';
  }

  @override
  String rangeThumn(String n) {
    return 'Thumn $n';
  }

  @override
  String rangeRub(String n) {
    return 'Rub $n';
  }

  @override
  String get listSeparator => ', ';

  @override
  String get prayerFajr => 'Fajr';

  @override
  String get prayerDhuhr => 'Dhuhr';

  @override
  String get prayerAsr => 'Asr';

  @override
  String get prayerMaghrib => 'Maghrib';

  @override
  String get prayerIsha => 'Isha';

  @override
  String slotPrayer(String start) {
    return 'After $start';
  }

  @override
  String slotPrayerToPrayer(String start, String end) {
    return 'After $start to $end';
  }

  @override
  String slotPrayerToClock(String start, String end) {
    return 'After $start to $end';
  }

  @override
  String slotClock(String start) {
    return '$start';
  }

  @override
  String slotClockToClock(String start, String end) {
    return '$start to $end';
  }

  @override
  String slotClockToPrayer(String start, String end) {
    return '$start to $end';
  }

  @override
  String slotHoursRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String slotSummaryPrayerHour(String day, String start, String hour) {
    return '$day after $start ($hour)';
  }

  @override
  String slotSummaryPrayerHourToPrayer(
    String day,
    String start,
    String hour,
    String end,
  ) {
    return '$day after $start ($hour) to $end';
  }

  @override
  String slotSummaryPrayerHourToClock(
    String day,
    String start,
    String hour,
    String end,
  ) {
    return '$day after $start ($hour) to $end';
  }

  @override
  String slotSummaryPrayer(String day, String start) {
    return '$day after $start';
  }

  @override
  String slotSummaryPrayerToPrayer(String day, String start, String end) {
    return '$day after $start to $end';
  }

  @override
  String slotSummaryPrayerToClock(String day, String start, String end) {
    return '$day after $start to $end';
  }

  @override
  String slotSummaryClock(String day, String start) {
    return '$day $start';
  }

  @override
  String slotSummaryClockToPrayer(String day, String start, String end) {
    return '$day $start to $end';
  }

  @override
  String slotSummaryClockToClock(String day, String start, String end) {
    return '$day $start to $end';
  }

  @override
  String homeSlotMore(String line, String count) {
    return '$line · $count';
  }

  @override
  String parentNextClass(String slot) {
    return 'Next class: $slot';
  }

  @override
  String get homeKpiNoClassesToday => 'No classes today';

  @override
  String get scheduleTitle => 'Class schedule';

  @override
  String get scheduleEdit => 'Edit';

  @override
  String get scheduleNone => 'No times set';

  @override
  String get scheduleAdd => 'Add';

  @override
  String get scheduleNeedsWilaya => 'Choose the wilaya to show prayer times';

  @override
  String get scheduleAddSlot => 'Add a time';

  @override
  String scheduleRemoveSlot(int n) {
    return 'Remove time $n';
  }

  @override
  String get scheduleMax => 'At most 14 times';

  @override
  String get slotDay => 'Day';

  @override
  String get slotStart => 'Start';

  @override
  String get slotEnd => 'End';

  @override
  String get slotNoEnd => 'No end';

  @override
  String get slotClearEnd => 'Clear the end';

  @override
  String get slotClockChoice => 'Clock time';

  @override
  String get slotErrOrder => 'The end must be after the start';

  @override
  String get slotErrDuplicate => 'This time is listed twice';

  @override
  String get scheduleUnsavedBody =>
      'You have not saved your changes to the schedule. Do you want to leave it?';

  @override
  String get scheduleUnsavedStay => 'Keep editing';

  @override
  String get prayerSettingsTitle => 'Prayer times';

  @override
  String get prayerSettingsHint =>
      'Times are calculated for the wilaya and shown beside the class schedules.';

  @override
  String get prayerSettingsSaved => 'Prayer times saved';

  @override
  String get prayerSettingsSave => 'Save prayer times';

  @override
  String get wilayaLabel => 'Wilaya';

  @override
  String get wilayaNone => 'Not set';

  @override
  String get wilayaClear => 'Clear the wilaya';

  @override
  String get wilayaSearch => 'Search by name or number';

  @override
  String get wilayaNoMatch => 'No matching wilaya';

  @override
  String get wilayaCredit => 'Location data: © OpenStreetMap contributors';

  @override
  String get correctionsTitle => 'Adjust the times';

  @override
  String get correctionsHint =>
      'Move each prayer up to 15 minutes either way to match the mosque\'s timetable.';

  @override
  String correctionEarlier(String prayer) {
    return '$prayer: one minute earlier';
  }

  @override
  String correctionLater(String prayer) {
    return '$prayer: one minute later';
  }

  @override
  String correctionMinutes(String value) {
    return '$value min';
  }
}
