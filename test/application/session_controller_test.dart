import 'dart:io';

import 'package:ielts_learning_2027/core/providers/providers.dart';
import 'package:ielts_learning_2027/core/services/premium_service.dart';
import 'package:ielts_learning_2027/data/repositories/settings_repository.dart';
import 'package:ielts_learning_2027/data/sources/content_loader.dart';
import 'package:ielts_learning_2027/domain/session/session_models.dart';
import 'package:ielts_learning_2027/domain/settings/app_settings.dart';
import 'package:ielts_learning_2027/features/session/application/session_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import '../helpers/hive_test_helper.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late ProviderContainer container;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('finland_session_');
    Hive.init(tempDir.path);
    await openTestHiveBoxes();

    final loader = ContentLoader();
    await loader.load();
    final settings = SettingsRepository();
    await settings.save(const AppSettings(onboardingComplete: true));

    container = ProviderContainer(
      overrides: [
        contentLoaderProvider.overrideWithValue(loader),
        premiumServiceProvider.overrideWith(
          (ref) => PremiumService(
            ref.watch(settingsRepositoryProvider),
            productId: 'test_product',
          ),
        ),
      ],
    );
  });

  tearDown(() async {
    container.read(sessionControllerProvider.notifier).stopExamTimer();
    container.dispose();
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  test('mock session starts in exam mode with timer', () async {
    final controller = container.read(sessionControllerProvider.notifier);
    final started = await controller.start(
      kind: SessionKind.mock,
      count: 5,
      resume: false,
      examDurationMinutes: 10,
      customTitle: 'Test mock',
    );

    expect(started, isTrue);
    final live = container.read(sessionControllerProvider);
    expect(live.active?.isExamMode, isTrue);
    expect(live.view?.mode.name, 'exam');
    expect(live.view?.timeRemaining, isNotNull);
    controller.stopExamTimer();
  });

  test('fixed academic reading mock has 12 detailed questions', () async {
    final controller = container.read(sessionControllerProvider.notifier);
    final started = await controller.start(
      kind: SessionKind.mock,
      mockId: 'mock_academic_reading_practice',
      resume: false,
      examDurationMinutes: 30,
    );
    controller.stopExamTimer();

    expect(started, isTrue);
    final live = container.read(sessionControllerProvider);
    expect(live.view?.total, greaterThanOrEqualTo(12));
    expect(live.view?.question.prompt, isNotEmpty);
    expect(live.view?.question.prompt.contains('Set '), isFalse);
  });

  test('exam timer ticks remaining time after start', () async {
    final controller = container.read(sessionControllerProvider.notifier);
    await controller.start(
      kind: SessionKind.mock,
      count: 3,
      resume: false,
      examDurationMinutes: 10,
    );

    final before =
        container.read(sessionControllerProvider).view!.timeRemaining!;
    await Future<void>.delayed(const Duration(seconds: 1));
    final after =
        container.read(sessionControllerProvider).view!.timeRemaining!;

    expect(after.inSeconds, lessThan(before.inSeconds));
    controller.stopExamTimer();
  });

  test('exam select saves answer without revealing', () async {
    final controller = container.read(sessionControllerProvider.notifier);
    await controller.start(
      kind: SessionKind.mock,
      count: 3,
      resume: false,
      examDurationMinutes: 5,
    );

    await controller.selectOption('a');
    final view = container.read(sessionControllerProvider).view!;
    expect(view.question.revealed, isFalse);
    expect(view.answeredCount, 1);
  });

  test('practice session builds review items on finish', () async {
    final controller = container.read(sessionControllerProvider.notifier);
    await controller.start(
      kind: SessionKind.quick,
      count: 1,
      resume: false,
    );

    await controller.selectOption('a');
    await controller.next();

    final live = container.read(sessionControllerProvider);
    expect(live.finishedResult, isNotNull);
    expect(live.reviewItems, isNotEmpty);
  });
}
