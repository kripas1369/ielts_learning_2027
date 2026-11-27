/// Next-step suggestions for the Stats screen. Pure so the rules can be
/// tested without storage or widgets.
enum RecommendationKind {
  reviewVocab,
  finishUnit,
  practiceTopic,
  writing,
  speaking,
}

class StudyRecommendation {
  const StudyRecommendation(
    this.kind, {
    this.unitId,
    this.topicId,
    this.accuracyPercent,
    this.count,
  });

  final RecommendationKind kind;
  final String? unitId;
  final String? topicId;
  final int? accuracyPercent;
  final int? count;
}

/// Builds up to three suggestions, most urgent first.
List<StudyRecommendation> recommendNextSteps({
  required int dueWords,
  required String? nextUnitId,
  required String? weakTopicId,
  required int? weakTopicAccuracy,
  required bool writingUnlocked,
}) {
  final result = <StudyRecommendation>[];
  if (dueWords > 0) {
    result.add(
      StudyRecommendation(RecommendationKind.reviewVocab, count: dueWords),
    );
  }
  if (weakTopicId != null &&
      weakTopicAccuracy != null &&
      weakTopicAccuracy < 70) {
    result.add(
      StudyRecommendation(
        RecommendationKind.practiceTopic,
        topicId: weakTopicId,
        accuracyPercent: weakTopicAccuracy,
      ),
    );
  }
  if (nextUnitId != null) {
    result.add(
      StudyRecommendation(RecommendationKind.finishUnit, unitId: nextUnitId),
    );
  }
  if (writingUnlocked && result.length < 3) {
    result.add(const StudyRecommendation(RecommendationKind.writing));
  }
  if (result.length < 3) {
    result.add(const StudyRecommendation(RecommendationKind.speaking));
  }
  return result.take(3).toList();
}
