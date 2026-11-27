import '../../features/skills/presentation/state/skills_view_state.dart';
import 'vocab_progress.dart';

MasteryLevel masteryFor(VocabWordProgress progress) {
  if (progress.attempts == 0) return MasteryLevel.unseen;
  if (progress.correct >= 5 && progress.wrong <= 1) return MasteryLevel.mastered;
  if (progress.correct >= 4) return MasteryLevel.strong;
  if (progress.correct >= 2) return MasteryLevel.familiar;
  return MasteryLevel.learning;
}
