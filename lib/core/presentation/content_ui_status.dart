import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/providers.dart';
import 'ui_status.dart';

/// Resolves whether bundled content is ready for tab screens.
final contentUiStatusProvider = Provider<UiStatus>((ref) {
  try {
    final content = ref.watch(contentRepositoryProvider);
    if (content.getTopics().isEmpty && content.getVocabWords().isEmpty) {
      return UiStatus.empty;
    }
    return UiStatus.data;
  } catch (_) {
    return UiStatus.loading;
  }
});
