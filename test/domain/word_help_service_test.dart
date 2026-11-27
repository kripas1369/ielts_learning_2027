import 'package:ielts_learning_2027/data/repositories/content_repository.dart';
import 'package:ielts_learning_2027/data/sources/content_loader.dart';
import 'package:ielts_learning_2027/domain/content/content_models.dart';
import 'package:ielts_learning_2027/domain/content/word_help_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('forQuestion matches vocab terms in promptFi', () {
    const question = Question(
      id: 'q1',
      topicId: 'vocab_academic',
      prompt: 'Test',
      promptFi: 'The reform led to a substantial increase and a coherent plan.',
      options: [
        QuestionOption(id: 'a', text: 'A', correct: true),
      ],
    );

    final content = ContentRepository(_FakeLoader());
    final service = WordHelpService(content);
    final chips = service.forQuestion(question);

    expect(chips.any((c) => c.term == 'substantial'), isTrue);
    expect(chips.any((c) => c.term == 'coherent'), isTrue);
  });

  test('forQuestion prefers explicit wordHelp from JSON', () {
    const question = Question(
      id: 'q2',
      topicId: 'reading_tfng',
      prompt: 'Test',
      options: [
        QuestionOption(id: 'a', text: 'A', correct: true),
      ],
      wordHelp: [
        QuestionWordHelp(id: 'wh1', term: 'implication', gloss: 'A likely result'),
      ],
    );

    final content = ContentRepository(_FakeLoader());
    final service = WordHelpService(content);
    final chips = service.forQuestion(question);

    expect(chips.length, 1);
    expect(chips.first.term, 'implication');
    expect(chips.first.gloss, 'A likely result');
  });
}

class _FakeLoader extends ContentLoader {
  @override
  CountryConfig get config => const CountryConfig(
    countryCode: 'ielts',
    examYear: 2027,
    primaryColorHex: '#1D4ED8',
    uiLanguages: ['en'],
    questionLanguages: ['en'],
    priceDisplay: r'$9.99',
    freeMockCount: 1,
    dailyChallengeSize: 10,
    quickSessionSize: 5,
  );

  @override
  List<VocabWord> get vocabWords => const [
    VocabWord(
      id: 'w1',
      term: 'substantial',
      gloss: 'large / ठूलो',
      categoryId: 'academic_core',
    ),
    VocabWord(
      id: 'w2',
      term: 'coherent',
      gloss: 'logical / सुसंगत',
      categoryId: 'academic_core',
    ),
  ];
}
