import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../config/ad_config.dart';
import '../storage/storage_service.dart';

/// Persists ad cadence counters and temporary unlocks.
class AdUnlockStore {
  AdUnlockStore();

  static const _topicCountKey = 'ad_topic_open_count';
  static const _unlockMapKey = 'ad_unlock_until';

  Box get _box {
    if (!Hive.isBoxOpen(HiveBoxes.meta)) {
      throw StateError('Meta box not open');
    }
    return StorageService.meta;
  }

  bool get isAvailable => Hive.isBoxOpen(HiveBoxes.meta);

  int topicOpenCount() {
    if (!isAvailable) return 0;
    return (_box.get(_topicCountKey) as int?) ?? 0;
  }

  /// Increments and returns whether this open should show an interstitial.
  bool registerTopicOpenAndShouldShowAd() {
    if (!isAvailable) return false;
    final next = topicOpenCount() + 1;
    _box.put(_topicCountKey, next);
    return (next - 1) % AdConfig.topicAdEvery == 0;
  }

  bool isUnlocked(String contentId, {DateTime? now}) {
    if (!isAvailable) return false;
    final until = unlockUntil(contentId);
    if (until == null) return false;
    return until.isAfter(now ?? DateTime.now());
  }

  DateTime? unlockUntil(String contentId) {
    if (!isAvailable) return null;
    final raw = _box.get(_unlockMapKey);
    if (raw is! Map) return null;
    final value = raw[contentId];
    if (value is! String) return null;
    return DateTime.tryParse(value);
  }

  Future<void> unlock(
    String contentId, {
    Duration duration = AdConfig.unlockDuration,
    DateTime? now,
  }) async {
    if (!isAvailable) return;
    final map = Map<String, dynamic>.from(
      (_box.get(_unlockMapKey) as Map?) ?? const {},
    );
    final until = (now ?? DateTime.now()).add(duration);
    map[contentId] = until.toIso8601String();
    await _box.put(_unlockMapKey, map);
    debugPrint('AdUnlockStore: unlocked $contentId until $until');
  }

  /// Drops expired unlock entries so the map stays small.
  Future<void> pruneExpired({DateTime? now}) async {
    if (!isAvailable) return;
    final raw = _box.get(_unlockMapKey);
    if (raw is! Map) return;
    final clock = now ?? DateTime.now();
    final map = Map<String, dynamic>.from(raw);
    final before = map.length;
    map.removeWhere((_, value) {
      if (value is! String) return true;
      final until = DateTime.tryParse(value);
      return until == null || !until.isAfter(clock);
    });
    if (map.length != before) {
      await _box.put(_unlockMapKey, map);
    }
  }
}
