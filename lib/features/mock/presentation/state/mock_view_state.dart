import 'package:flutter/foundation.dart';

@immutable
class MockItemViewState {
  const MockItemViewState({
    required this.id,
    required this.title,
    required this.questionCount,
    required this.minutes,
    this.lastScorePercent,
    this.locked = false,
    this.levelCode,
  });

  final String id;
  final String title;
  final int questionCount;
  final int minutes;
  final int? lastScorePercent;
  final bool locked;

  /// Band-range label used to group the hub.
  final String? levelCode;
}

@immutable
class MockHubViewState {
  const MockHubViewState({
    required this.mocks,
    this.bestScorePercent,
    this.averageScorePercent,
    this.completedCount = 0,
    this.isPremium = false,
    this.simulatorLocked = false,
    this.examDayLocked = false,
    this.adVisible = false,
  });

  final List<MockItemViewState> mocks;
  final int? bestScorePercent;
  final int? averageScorePercent;
  final int completedCount;
  final bool isPremium;
  final bool simulatorLocked;
  final bool examDayLocked;
  final bool adVisible;

  bool get hasHistory => completedCount > 0;
}

/// One cell in the exam question grid.
@immutable
class GridItemViewState {
  const GridItemViewState({
    required this.index,
    required this.answered,
    this.flagged = false,
  });

  final int index;
  final bool answered;
  final bool flagged;
}

abstract final class MockFixtures {
  static const MockHubViewState hub = MockHubViewState(
    bestScorePercent: 84,
    averageScorePercent: 71,
    completedCount: 5,
    adVisible: true,
    mocks: [
      MockItemViewState(
        id: 'mock_1',
        title: 'Mock exam 1',
        questionCount: 30,
        minutes: 45,
        lastScorePercent: 84,
      ),
      MockItemViewState(
        id: 'mock_2',
        title: 'Mock exam 2',
        questionCount: 30,
        minutes: 45,
        lastScorePercent: 66,
      ),
      MockItemViewState(
        id: 'mock_3',
        title: 'Mock exam 3',
        questionCount: 30,
        minutes: 45,
        locked: true,
      ),
      MockItemViewState(
        id: 'mock_4',
        title: 'Mock exam 4',
        questionCount: 30,
        minutes: 45,
        locked: true,
      ),
    ],
  );

  static const MockHubViewState empty = MockHubViewState(
    mocks: [
      MockItemViewState(
        id: 'mock_1',
        title: 'Mock exam 1',
        questionCount: 30,
        minutes: 45,
      ),
      MockItemViewState(
        id: 'mock_2',
        title: 'Mock exam 2',
        questionCount: 30,
        minutes: 45,
        locked: true,
      ),
    ],
    adVisible: true,
  );
}
