import '../../../../l10n/app_localizations.dart';
import 'skills_view_state.dart';

/// Shared by every screen that displays a mastery level.
String masteryLabel(AppL10n l, MasteryLevel level) => switch (level) {
  MasteryLevel.unseen => l.masteryUnseen,
  MasteryLevel.learning => l.masteryLearning,
  MasteryLevel.familiar => l.masteryFamiliar,
  MasteryLevel.strong => l.masteryStrong,
  MasteryLevel.mastered => l.masteryMastered,
};
