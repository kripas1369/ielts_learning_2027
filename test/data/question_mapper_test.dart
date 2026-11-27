import 'package:ielts_learning_2027/core/widgets/answer_option.dart';
import 'package:ielts_learning_2027/data/mappers/question_mapper.dart';
import 'package:ielts_learning_2027/domain/content/content_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const questionWithTts = Question(
    id: 'q1',
    topicId: 'reading_tfng',
    prompt: 'Choose the best answer for "substantial" (large).',
    promptFi: '"substantial" (ठूलो) को सही अर्थ छान्नुहोस्।',
    ttsText: 'substantial',
    skill: 'reading',
    level: CefrLevel.b2,
    options: [
      QuestionOption(id: 'a', text: 'large', correct: true),
      QuestionOption(id: 'b', text: 'minor', correct: false),
      QuestionOption(id: 'c', text: 'uncertain', correct: false),
    ],
  );

  test('English primary with bilingual shows Nepali secondary and English TTS', () {
    final view = QuestionMapper.toViewState(
      question: questionWithTts,
      topicTitle: 'Reading: True / False / Not Given',
      bilingual: true,
      bookmarked: false,
      hasNote: false,
      questionLanguageCode: 'en',
    );
    expect(view.prompt, 'Choose the best answer for "substantial" (large).');
    expect(view.promptSecondary, '"substantial" (ठूलो) को सही अर्थ छान्नुहोस्।');
    expect(view.ttsText, 'substantial');
    expect(view.audioAvailable, isTrue);
  });

  test('Nepali primary (fi) shows Nepali first and still speaks English ttsText', () {
    final view = QuestionMapper.toViewState(
      question: questionWithTts,
      topicTitle: 'Reading: True / False / Not Given',
      bilingual: false,
      bookmarked: false,
      hasNote: false,
      questionLanguageCode: 'fi',
    );
    expect(view.prompt, '"substantial" (ठूलो) को सही अर्थ छान्नुहोस्।');
    expect(view.promptSecondary, 'Choose the best answer for "substantial" (large).');
    expect(view.ttsText, 'substantial');
    expect(view.audioAvailable, isTrue);
  });

  test('Never sends Nepali promptFi to TTS when ttsText is null', () {
    const nepaliPromptNoTts = Question(
      id: 'q2',
      topicId: 'vocab_academic',
      prompt: 'What does "coherent" mean?',
      promptFi: '"coherent" को अर्थ के हो?',
      options: [
        QuestionOption(id: 'a', text: 'logical', correct: true),
        QuestionOption(id: 'b', text: 'expensive', correct: false),
      ],
    );
    final view = QuestionMapper.toViewState(
      question: nepaliPromptNoTts,
      topicTitle: 'Vocabulary: Academic words',
      bilingual: true,
      bookmarked: false,
      hasNote: false,
      questionLanguageCode: 'fi',
    );
    expect(view.audioAvailable, isFalse);
    expect(view.ttsText, isNull);
  });

  test('Audio is available when audioAsset is present even without ttsText', () {
    const audioAssetQuestion = Question(
      id: 'q3',
      topicId: 'listening_p1',
      prompt: 'Listen and choose.',
      promptFi: 'सुन्नुहोस् र छान्नुहोस्।',
      audioAsset: 'assets/audio/listening_01.mp3',
      options: [
        QuestionOption(id: 'a', text: 'Monday', correct: true),
      ],
    );
    final view = QuestionMapper.toViewState(
      question: audioAssetQuestion,
      topicTitle: 'Listening Part 1',
      bilingual: false,
      bookmarked: false,
      hasNote: false,
    );
    expect(view.audioAvailable, isTrue);
    expect(view.audioAsset, 'assets/audio/listening_01.mp3');
    expect(view.ttsText, isNull);
  });

  test('Revealed options distinguish correct, correctNotChosen, incorrect, disabled', () {
    final view = QuestionMapper.toViewState(
      question: questionWithTts,
      topicTitle: 'Reading: True / False / Not Given',
      bilingual: false,
      bookmarked: false,
      hasNote: false,
      selectedOptionId: 'b',
      revealed: true,
      isCorrect: false,
    );
    expect(view.options[0].state, AnswerVisualState.correctNotChosen);
    expect(view.options[1].state, AnswerVisualState.incorrect);
    expect(view.options[2].state, AnswerVisualState.disabled);
  });
}
