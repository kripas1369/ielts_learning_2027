import 'package:flutter/foundation.dart';

import '../../../../core/presentation/ui_status.dart';

/// Deliberately generic: a future country pack renames the module, not this
/// model.
enum MasteryLevel { unseen, learning, familiar, strong, mastered }

extension MasteryLevelX on MasteryLevel {
  double get fraction => switch (this) {
    MasteryLevel.unseen => 0,
    MasteryLevel.learning => 0.25,
    MasteryLevel.familiar => 0.5,
    MasteryLevel.strong => 0.75,
    MasteryLevel.mastered => 1,
  };
}

@immutable
class VocabWordViewState {
  const VocabWordViewState({
    required this.id,
    required this.term,
    required this.gloss,
    required this.mastery,
    this.pronunciation,
    this.plural,
    this.cefrLevel,
    this.nepaliMeaning,
    this.englishMeaning,
    this.exampleTerm,
    this.exampleGloss,
    this.exampleEn,
    this.categoryTitle,
    this.audioAvailable = true,
    this.saved = false,
  });

  final String id;

  /// The word in the language being learned.
  final String term;

  /// The meaning in the user's interface language.
  final String gloss;
  final MasteryLevel mastery;
  final String? pronunciation;
  final String? plural;
  final String? cefrLevel;
  final String? nepaliMeaning;
  final String? englishMeaning;
  final String? exampleTerm;
  final String? exampleGloss;
  final String? exampleEn;
  final String? categoryTitle;
  final bool audioAvailable;
  final bool saved;

  VocabWordViewState copyWith({bool? saved, MasteryLevel? mastery}) {
    return VocabWordViewState(
      id: id,
      term: term,
      gloss: gloss,
      mastery: mastery ?? this.mastery,
      pronunciation: pronunciation,
      plural: plural,
      cefrLevel: cefrLevel,
      nepaliMeaning: nepaliMeaning,
      englishMeaning: englishMeaning,
      exampleTerm: exampleTerm,
      exampleGloss: exampleGloss,
      exampleEn: exampleEn,
      categoryTitle: categoryTitle,
      audioAvailable: audioAvailable,
      saved: saved ?? this.saved,
    );
  }
}

@immutable
class VocabCategoryViewState {
  const VocabCategoryViewState({
    required this.id,
    required this.title,
    required this.wordCount,
    required this.learnedCount,
    this.locked = false,
  });

  final String id;
  final String title;
  final int wordCount;
  final int learnedCount;
  final bool locked;

  double get progress => wordCount == 0 ? 0 : learnedCount / wordCount;
}

@immutable
class PhraseViewState {
  const PhraseViewState({
    required this.id,
    required this.term,
    required this.gloss,
    this.audioAvailable = true,
  });

  final String id;
  final String term;
  final String gloss;
  final bool audioAvailable;
}

@immutable
class PhraseCategoryViewState {
  const PhraseCategoryViewState({
    required this.id,
    required this.title,
    required this.phraseCount,
  });

  final String id;
  final String title;
  final int phraseCount;
}

@immutable
class SkillsDashboardViewState {
  const SkillsDashboardViewState({
    required this.totalWords,
    required this.learnedWords,
    required this.masteredWords,
    required this.categories,
    required this.wordOfDay,
    this.todayDone = 0,
    this.todayGoal = 5,
    this.dueForReview = 0,
    this.savedWords = 0,
    this.difficultWords = 0,
    this.isPremium = false,
    this.spellingLocked = false,
    this.smartReviewLocked = false,
    this.adVisible = false,
    this.status = UiStatus.data,
    this.cefrLevel,
    this.revisionToday = 0,
    this.continueUnitId,
    this.continueUnitTitle,
  });

  final int totalWords;
  final int learnedWords;
  final int masteredWords;
  final List<VocabCategoryViewState> categories;
  final VocabWordViewState wordOfDay;
  final int todayDone;
  final int todayGoal;
  final int dueForReview;
  final int savedWords;
  final int difficultWords;
  final bool isPremium;
  final bool spellingLocked;
  final bool smartReviewLocked;
  final bool adVisible;
  final UiStatus status;

  /// Working band-tier label, shown as a badge on the today card.
  final String? cefrLevel;

  /// Words the daily smart revision covers today.
  final int revisionToday;

  /// Next unlocked, unpassed course unit, for "Continue learning".
  final String? continueUnitId;
  final String? continueUnitTitle;
}

enum FlashcardDirection { termToGloss, glossToTerm }

@immutable
class FlashcardViewState {
  const FlashcardViewState({
    required this.word,
    required this.index,
    required this.total,
    required this.revealed,
    this.direction = FlashcardDirection.termToGloss,
  });

  final VocabWordViewState word;
  final int index;
  final int total;
  final bool revealed;
  final FlashcardDirection direction;

  double get progress => total == 0 ? 0 : (index + 1) / total;
}

abstract final class SkillsFixtures {
  static const VocabWordViewState wordOfDay = VocabWordViewState(
    id: 'w_1',
    term: 'substantial',
    gloss: 'large or considerable / ठूलो, उल्लेखनीय',
    mastery: MasteryLevel.learning,
    pronunciation: 'sub-STAN-shul',
    exampleTerm: 'The reform led to a substantial increase in revenue.',
    exampleGloss: 'The reform led to a substantial increase in revenue.',
    categoryTitle: 'Academic core words',
  );

  static const List<VocabWordViewState> deck = [
    wordOfDay,
    VocabWordViewState(
      id: 'w_2',
      term: 'implication',
      gloss: 'a likely result / असर, परिणाम',
      mastery: MasteryLevel.unseen,
      pronunciation: 'im-pli-KAY-shun',
      exampleTerm: 'The study has important implications for policy.',
      exampleGloss: 'The study has important implications for policy.',
      categoryTitle: 'Academic core words',
    ),
    VocabWordViewState(
      id: 'w_3',
      term: 'mitigate',
      gloss: 'to reduce the severity / कम गर्नु',
      mastery: MasteryLevel.familiar,
      pronunciation: 'MIT-i-gayt',
      exampleTerm: 'New policies were introduced to mitigate pollution.',
      exampleGloss: 'New policies were introduced to mitigate pollution.',
      categoryTitle: 'Academic core words',
    ),
    VocabWordViewState(
      id: 'w_4',
      term: 'coherent',
      gloss: 'logical and well connected / सुसंगत',
      mastery: MasteryLevel.strong,
      pronunciation: 'koh-HEER-ent',
      exampleTerm: 'Use linking words to make your essay coherent.',
      exampleGloss: 'Use linking words to make your essay coherent.',
      categoryTitle: 'Academic core words',
    ),
  ];

  static const List<VocabCategoryViewState> categories = [
    VocabCategoryViewState(
      id: 'academic_core',
      title: 'Academic core words',
      wordCount: 60,
      learnedCount: 48,
    ),
    VocabCategoryViewState(
      id: 'academic_writing',
      title: 'Academic writing',
      wordCount: 90,
      learnedCount: 31,
    ),
    VocabCategoryViewState(
      id: 'discussion',
      title: 'Discussion phrases',
      wordCount: 120,
      learnedCount: 12,
    ),
    VocabCategoryViewState(
      id: 'environment',
      title: 'Environment & society',
      wordCount: 85,
      learnedCount: 0,
      locked: true,
    ),
    VocabCategoryViewState(
      id: 'education',
      title: 'Education & technology',
      wordCount: 110,
      learnedCount: 0,
      locked: true,
    ),
  ];

  static const List<PhraseViewState> phrases = [
    PhraseViewState(
      id: 'p_1',
      term: 'In my opinion, the main advantage is...',
      gloss: 'मेरो विचारमा, मुख्य फाइदा हो...',
    ),
    PhraseViewState(
      id: 'p_2',
      term: 'It is widely argued that...',
      gloss: 'व्यापक रूपमा तर्क गरिन्छ कि...',
    ),
    PhraseViewState(
      id: 'p_3',
      term: 'Could you clarify what you mean by...?',
      gloss: 'तपाईंको भनाइको अर्थ स्पष्ट पार्नुहुन्छ?',
    ),
    PhraseViewState(
      id: 'p_4',
      term: 'To put it another way,...',
      gloss: 'अर्को शब्दमा भन्दा,...',
    ),
  ];

  static const SkillsDashboardViewState dashboard = SkillsDashboardViewState(
    totalWords: 1000,
    learnedWords: 214,
    masteredWords: 86,
    categories: categories,
    wordOfDay: wordOfDay,
    todayDone: 3,
    todayGoal: 5,
    dueForReview: 18,
    savedWords: 12,
    difficultWords: 9,
    adVisible: true,
  );
}
