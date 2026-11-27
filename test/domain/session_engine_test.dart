import 'package:ielts_learning_2027/data/repositories/content_repository.dart';
import 'package:ielts_learning_2027/data/repositories/progress_repository.dart';
import 'package:ielts_learning_2027/data/sources/content_loader.dart';
import 'package:ielts_learning_2027/domain/content/content_models.dart';
import 'package:ielts_learning_2027/domain/session/session_engine.dart';
import 'package:ielts_learning_2027/domain/session/session_models.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeContentLoader extends ContentLoader {
  _FakeContentLoader(
    this._questions,
    this._topics, [
    List<MockExam> mocks = const [],
  ]) : _mocks = mocks;

  final List<Question> _questions;
  final List<Topic> _topics;
  final List<MockExam> _mocks;

  @override
  CountryConfig get config => const CountryConfig(
    countryCode: 'FI',
    examYear: 2027,
    primaryColorHex: '#003580',
    uiLanguages: ['en'],
    questionLanguages: ['en'],
    priceDisplay: r'$9.99',
    freeMockCount: 1,
    dailyChallengeSize: 3,
    quickSessionSize: 2,
  );

  @override
  List<Topic> get topics => _topics;

  @override
  List<Question> get questions => _questions;

  @override
  List<MockExam> get mocks => _mocks;
}

void main() {
  late SessionEngine engine;
  late ContentRepository content;
  late ProgressRepository progress;

  final questions = [
    const Question(
      id: 'q1',
      topicId: 'gov',
      prompt: 'Q1',
      options: [
        QuestionOption(id: 'a', text: 'A', correct: true),
        QuestionOption(id: 'b', text: 'B', correct: false),
      ],
    ),
    const Question(
      id: 'q2',
      topicId: 'gov',
      prompt: 'Q2',
      options: [
        QuestionOption(id: 'a', text: 'A', correct: false),
        QuestionOption(id: 'b', text: 'B', correct: true),
      ],
    ),
    const Question(
      id: 'q3',
      topicId: 'life',
      prompt: 'Q3',
      options: [
        QuestionOption(id: 'a', text: 'A', correct: true),
        QuestionOption(id: 'b', text: 'B', correct: false),
      ],
    ),
  ];

  setUp(() {
    content = ContentRepository(
      _FakeContentLoader(
        questions,
        const [
          Topic(id: 'gov', title: 'Government', questionCount: 2),
          Topic(id: 'life', title: 'Life', questionCount: 1),
        ],
      ),
    );
    progress = ProgressRepository();
    engine = SessionEngine(content: content, progress: progress);
  });

  test('buildDeck filters by topic', () {
    final deck = engine.buildDeck(
      kind: SessionKind.topic,
      topicId: 'gov',
      count: 10,
    );
    expect(deck, ['q1', 'q2']);
  });

  test('isAnswerCorrect reads option flags', () {
    expect(engine.isAnswerCorrect(questions.first, 'a'), isTrue);
    expect(engine.isAnswerCorrect(questions.first, 'b'), isFalse);
  });

  test('titleFor uses topic title', () {
    expect(
      engine.titleFor(SessionKind.topic, topicId: 'gov'),
      'Government',
    );
  });

  test('buildMockDeck uses fixed question ids', () {
    final mockContent = ContentRepository(
      _FakeContentLoader(
        questions,
        const [
          Topic(id: 'gov', title: 'Government', questionCount: 2),
          Topic(id: 'life', title: 'Life', questionCount: 1),
        ],
        const [
          MockExam(
            id: 'mock_1',
            title: 'Mock 1',
            questionCount: 2,
            minutes: 30,
            questionIds: ['q2', 'q1'],
          ),
        ],
      ),
    );
    final mockEngine = SessionEngine(content: mockContent, progress: progress);
    expect(mockEngine.buildMockDeck('mock_1'), ['q2', 'q1']);
    expect(mockEngine.buildMockDeck('missing'), isEmpty);
  });

  test('scoreExam counts correct, incorrect, and unanswered', () {
    final score = engine.scoreExam(
      questionIds: ['q1', 'q2', 'q3'],
      answers: {
        'q1': 'a',
        'q2': 'a',
      },
    );

    expect(score.correct, 1);
    expect(score.unanswered, 1);
    expect(score.incorrect, 1);
    expect(score.total, 3);
    expect(score.weakestTopic, isNotNull);
    expect(score.topicStats['Government']!.correct, 1);
    expect(score.topicStats['Government']!.total, 2);
  });
}
