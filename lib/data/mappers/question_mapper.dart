import '../../core/widgets/answer_option.dart';
import '../../domain/content/content_models.dart';
import '../../features/session/presentation/state/session_view_state.dart';

const _letters = ['A', 'B', 'C', 'D', 'E', 'F'];

class QuestionMapper {
  /// Maps a content [Question] into UI state.
  ///
  /// When the learner prefers Nepali stems (`questionLanguageCode == 'fi'`),
  /// the Nepali prompt is shown primary and English secondary.
  /// Audio is enabled only when an English [Question.ttsText] or bundled
  /// [Question.audioAsset] is present — never speaking Nepali Devanagari
  /// through `de-DE` TTS.
  static QuestionViewState toViewState({
    required Question question,
    required String topicTitle,
    required bool bilingual,
    required bool bookmarked,
    required bool hasNote,
    String questionLanguageCode = 'en',
    List<WordHelpChipViewState> wordHelp = const [],
    String? selectedOptionId,
    bool revealed = false,
    bool? isCorrect,
  }) {
    final promptEn = question.prompt;
    final promptNe = question.promptFi?.trim();
    final hasNe = promptNe != null && promptNe.isNotEmpty;
    final preferNe = questionLanguageCode == 'fi' && hasNe;

    final String primary;
    final String? secondary;
    if (preferNe) {
      primary = promptNe;
      secondary = promptEn;
    } else if (bilingual && hasNe) {
      primary = promptEn;
      secondary = promptNe;
    } else {
      primary = promptEn;
      secondary = null;
    }

    final englishTts = question.ttsText?.trim();
    final hasEnglishTts = englishTts != null && englishTts.isNotEmpty;
    final hasAudioAsset =
        question.audioAsset != null && question.audioAsset!.trim().isNotEmpty;

    return QuestionViewState(
      id: question.id,
      prompt: primary,
      promptSecondary: secondary,
      topicTitle: topicTitle,
      imageAsset: question.imageAsset,
      audioAvailable: hasAudioAsset || hasEnglishTts,
      audioAsset: hasAudioAsset ? question.audioAsset : null,
      ttsText: hasEnglishTts ? englishTts : null,
      explanation: question.explanation,
      sourceTitle: question.sourceTitle,
      bookmarked: bookmarked,
      hasNote: hasNote,
      wordHelp: wordHelp,
      revealed: revealed,
      isCorrect: isCorrect ?? false,
      options: [
        for (var i = 0; i < question.options.length; i++)
          _mapOption(
            question.options[i],
            letter: _letters[i],
            selectedOptionId: selectedOptionId,
            revealed: revealed,
            correctOptionId: question.correctOption?.id,
          ),
      ],
    );
  }

  static OptionViewState _mapOption(
    QuestionOption option, {
    required String letter,
    required String? selectedOptionId,
    required bool revealed,
    required String? correctOptionId,
  }) {
    final isSelected = option.id == selectedOptionId;
    final isCorrectOption = option.id == correctOptionId || option.correct;

    AnswerVisualState state;
    if (!revealed) {
      state = isSelected ? AnswerVisualState.selected : AnswerVisualState.idle;
    } else if (isCorrectOption) {
      state = isSelected
          ? AnswerVisualState.correct
          : AnswerVisualState.correctNotChosen;
    } else if (isSelected) {
      state = AnswerVisualState.incorrect;
    } else {
      state = AnswerVisualState.disabled;
    }

    return OptionViewState(
      id: option.id,
      letter: letter,
      text: option.text,
      state: state,
    );
  }
}
