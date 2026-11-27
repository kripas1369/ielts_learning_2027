import 'package:flutter/foundation.dart';

import '../../../../core/widgets/answer_option.dart';

/// UI-side contract for the question player.
///
/// Screens read only these objects. The engine owner replaces the fixtures at
/// the bottom of this file with real providers of the same shape.
@immutable
class WordHelpChipViewState {
  const WordHelpChipViewState({
    required this.id,
    required this.term,
    required this.gloss,
  });

  final String id;
  final String term;
  final String gloss;
}

@immutable
class OptionViewState {
  const OptionViewState({
    required this.id,
    required this.letter,
    required this.text,
    required this.state,
  });

  final String id;
  final String letter;
  final String text;
  final AnswerVisualState state;

  OptionViewState copyWith({AnswerVisualState? state}) => OptionViewState(
    id: id,
    letter: letter,
    text: text,
    state: state ?? this.state,
  );
}

@immutable
class QuestionViewState {
  const QuestionViewState({
    required this.id,
    required this.prompt,
    required this.topicTitle,
    required this.options,
    this.promptSecondary,
    this.imageAsset,
    this.audioAvailable = false,
    this.audioPlaying = false,
    this.audioAsset,
    this.ttsText,
    this.revealed = false,
    this.isCorrect = false,
    this.explanation,
    this.sourceTitle,
    this.bookmarked = false,
    this.hasNote = false,
    this.wordHelp = const [],
  });

  final String id;
  final String prompt;

  /// Second language line, shown when bilingual mode is on.
  final String? promptSecondary;
  final String topicTitle;
  final List<OptionViewState> options;
  final String? imageAsset;
  final bool audioAvailable;
  final bool audioPlaying;

  /// Bundled MP3 recording of the Skills prompt, when one exists.
  final String? audioAsset;

  /// Skills text for TTS. Never English — avoids speaking EN with a fi-FI voice.
  final String? ttsText;

  /// True once the answer has been checked and feedback may be shown.
  final bool revealed;
  final bool isCorrect;
  final String? explanation;
  final String? sourceTitle;
  final bool bookmarked;
  final bool hasNote;
  final List<WordHelpChipViewState> wordHelp;

  bool get hasSelection => options.any(
    (o) =>
        o.state == AnswerVisualState.selected ||
        o.state == AnswerVisualState.correct ||
        o.state == AnswerVisualState.incorrect,
  );

  String? get correctOptionText => options
      .where(
        (o) =>
            o.state == AnswerVisualState.correct ||
            o.state == AnswerVisualState.correctNotChosen,
      )
      .map((o) => o.text)
      .firstOrNull;

  QuestionViewState copyWith({
    List<OptionViewState>? options,
    bool? revealed,
    bool? isCorrect,
    bool? bookmarked,
    bool? hasNote,
    bool? audioPlaying,
    List<WordHelpChipViewState>? wordHelp,
  }) {
    return QuestionViewState(
      id: id,
      prompt: prompt,
      promptSecondary: promptSecondary,
      topicTitle: topicTitle,
      options: options ?? this.options,
      imageAsset: imageAsset,
      audioAvailable: audioAvailable,
      audioPlaying: audioPlaying ?? this.audioPlaying,
      audioAsset: audioAsset,
      ttsText: ttsText,
      revealed: revealed ?? this.revealed,
      isCorrect: isCorrect ?? this.isCorrect,
      explanation: explanation,
      sourceTitle: sourceTitle,
      bookmarked: bookmarked ?? this.bookmarked,
      hasNote: hasNote ?? this.hasNote,
      wordHelp: wordHelp ?? this.wordHelp,
    );
  }
}

/// How the player behaves. Exam mode hides feedback until submission.
enum SessionMode { practice, review, exam }

@immutable
class SessionViewState {
  const SessionViewState({
    required this.title,
    required this.index,
    required this.total,
    required this.question,
    this.mode = SessionMode.practice,
    this.timeRemaining,
    this.adVisible = false,
    this.canGoBack = false,
    this.answeredCount,
    this.paused = false,
  });

  final String title;

  /// Zero-based position, displayed as index + 1.
  final int index;
  final int total;
  final QuestionViewState question;
  final SessionMode mode;
  final Duration? timeRemaining;
  final bool adVisible;
  final bool canGoBack;

  /// Exam mode only: how many questions carry an answer, used by the submit
  /// confirmation. Falls back to the current position when absent.
  final int? answeredCount;

  /// Exam mode only: the countdown is frozen. Options remain interactive.
  final bool paused;

  double get progress => total == 0 ? 0 : (index + 1) / total;

  SessionViewState copyWith({
    int? index,
    QuestionViewState? question,
    Duration? timeRemaining,
    bool? paused,
  }) {
    return SessionViewState(
      title: title,
      index: index ?? this.index,
      total: total,
      question: question ?? this.question,
      mode: mode,
      timeRemaining: timeRemaining ?? this.timeRemaining,
      adVisible: adVisible,
      canGoBack: canGoBack,
      answeredCount: answeredCount,
      paused: paused ?? this.paused,
    );
  }
}

@immutable
class SessionReviewItem {
  const SessionReviewItem({
    required this.questionId,
    required this.prompt,
    required this.topicTitle,
    required this.selectedOptionText,
    required this.correctOptionText,
    required this.isCorrect,
    this.explanation,
    this.unanswered = false,
  });

  final String questionId;
  final String prompt;
  final String topicTitle;
  final String? selectedOptionText;
  final String correctOptionText;
  final bool isCorrect;
  final String? explanation;
  final bool unanswered;
}

@immutable
class TopicBreakdown {
  const TopicBreakdown({
    required this.title,
    required this.percent,
    this.weak = false,
  });

  final String title;
  final int percent;
  final bool weak;
}

@immutable
class SessionResultViewState {
  const SessionResultViewState({
    required this.title,
    required this.congratulation,
    required this.correct,
    required this.incorrect,
    required this.total,
    this.unanswered = 0,
    this.breakdown = const [],
    this.weakestTopic,
    this.streakDays,
    this.wordsPracticed,
    this.adVisible = false,
  });

  final String title;
  final String congratulation;
  final int correct;
  final int incorrect;
  final int unanswered;
  final int total;
  final List<TopicBreakdown> breakdown;
  final String? weakestTopic;
  final int? streakDays;
  final int? wordsPracticed;
  final bool adVisible;

  int get percent => total == 0 ? 0 : ((correct / total) * 100).round();
}

/// Fixtures used by the dev gallery until the engine is wired.
abstract final class SessionFixtures {
  static QuestionViewState question({
    bool revealed = false,
    bool bilingual = false,
  }) {
    return QuestionViewState(
      id: 'q_demo_1',
      prompt: 'In IELTS Reading, when should you choose NOT GIVEN?',
      promptSecondary: bilingual ? 'IELTS Reading मा NOT GIVEN कहिले छान्नुहुन्छ?' : null,
      topicTitle: 'Reading: True / False / Not Given',
      audioAvailable: true,
      explanation:
          'NOT GIVEN means the passage does not say either way. Choose FALSE only '
          'when the passage contradicts the statement. / NOT GIVEN मा अनुच्छेदले '
          'त्यो कुरा भन्दैन। FALSE तब मात्र छान्नुहोस् जब अनुच्छेदले कथनसँग विरोधाभास गर्छ।',
      sourceTitle: 'IELTS Learning 2027 · Reading',
      options: [
        OptionViewState(
          id: 'a',
          letter: 'A',
          text: 'The passage does not mention it',
          state: revealed
              ? AnswerVisualState.correct
              : AnswerVisualState.idle,
        ),
        const OptionViewState(
          id: 'b',
          letter: 'B',
          text: 'The passage says the opposite',
          state: AnswerVisualState.idle,
        ),
        const OptionViewState(
          id: 'c',
          letter: 'C',
          text: 'You already know it is true',
          state: AnswerVisualState.idle,
        ),
        const OptionViewState(
          id: 'd',
          letter: 'D',
          text: 'The answer is in the first paragraph',
          state: AnswerVisualState.idle,
        ),
      ],
      revealed: revealed,
      isCorrect: revealed,
    );
  }

  static List<QuestionViewState> deck() => [
    question(),
    const QuestionViewState(
      id: 'q_demo_2',
      prompt: 'Which word is closest in meaning to "substantial"?',
      topicTitle: 'Vocabulary: Academic words',
      options: [
        OptionViewState(
          id: 'a',
          letter: 'A',
          text: 'considerable',
          state: AnswerVisualState.idle,
        ),
        OptionViewState(
          id: 'b',
          letter: 'B',
          text: 'minor',
          state: AnswerVisualState.idle,
        ),
        OptionViewState(
          id: 'c',
          letter: 'C',
          text: 'uncertain',
          state: AnswerVisualState.idle,
        ),
        OptionViewState(
          id: 'd',
          letter: 'D',
          text: 'rare',
          state: AnswerVisualState.idle,
        ),
      ],
      explanation: 'Substantial means large or considerable, as in "a substantial increase". Learn the word with its common partners.',
      sourceTitle: 'IELTS Learning 2027 · Reading',
    ),
    const QuestionViewState(
      id: 'q_demo_3',
      prompt: 'Complete: Renewable energy ___ significantly over the past decade.',
      topicTitle: 'Writing: Grammar & cohesion',
      options: [
        OptionViewState(
          id: 'a',
          letter: 'A',
          text: 'has grown',
          state: AnswerVisualState.idle,
        ),
        OptionViewState(
          id: 'b',
          letter: 'B',
          text: 'grows',
          state: AnswerVisualState.idle,
        ),
        OptionViewState(
          id: 'c',
          letter: 'C',
          text: 'is growing',
          state: AnswerVisualState.idle,
        ),
        OptionViewState(
          id: 'd',
          letter: 'D',
          text: 'grew',
          state: AnswerVisualState.idle,
        ),
      ],
      explanation: 'Present perfect ("has grown") describes a trend that continues up to the present.',
      sourceTitle: 'IELTS Learning 2027 · Reading',
    ),
  ];

  static const SessionResultViewState result = SessionResultViewState(
    title: 'Session complete',
    congratulation: 'Strong session',
    correct: 8,
    incorrect: 2,
    total: 10,
    streakDays: 6,
    breakdown: [
      TopicBreakdown(title: 'Reading: True / False / Not Given', percent: 90),
      TopicBreakdown(title: 'Vocabulary: Academic words', percent: 60, weak: true),
      TopicBreakdown(title: 'Writing: Grammar & cohesion', percent: 100),
    ],
    weakestTopic: 'Vocabulary: Academic words',
  );
}
