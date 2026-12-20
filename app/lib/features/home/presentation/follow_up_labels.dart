import 'package:api_client/api_client.dart';

import '../../../core/ui/status_pill.dart';
import '../../../l10n/app_localizations.dart';

typedef FollowUpReason = FollowUpDtoReasonEnum;

String followUpSentence(FollowUpReason r, AppLocalizations l) => switch (r) {
  FollowUpReason.ABSENT_TWICE => l.followUpAbsentTwice,
  FollowUpReason.WEAK_REVISION => l.followUpWeakRevision,
  FollowUpReason.NO_NEW_MEMORIZATION => l.followUpNoNewMemorization,
  _ => l.followUpOther,
};

({String label, PillTone tone}) followUpPill(FollowUpReason r, AppLocalizations l) => switch (r) {
  FollowUpReason.ABSENT_TWICE => (label: l.followUpPillAbsent, tone: PillTone.bad),
  FollowUpReason.WEAK_REVISION => (label: l.followUpPillRevision, tone: PillTone.warn),
  FollowUpReason.NO_NEW_MEMORIZATION => (label: l.followUpPillMemorization, tone: PillTone.warn),
  _ => (label: l.followUpPillOther, tone: PillTone.muted),
};
