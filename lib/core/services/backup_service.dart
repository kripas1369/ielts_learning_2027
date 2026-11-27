import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/storage_service.dart';
import '../../data/repositories/progress_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../domain/settings/app_settings.dart';
import '../providers/providers.dart';

/// Exports and imports local study data as JSON (clipboard-friendly).
class BackupService {
  BackupService(this._progress, this._settings);

  final ProgressRepository _progress;
  final SettingsRepository _settings;

  Future<String> exportJson() async {
    final progress = <String, dynamic>{};
    for (final key in StorageService.progress.keys) {
      progress[key as String] = StorageService.progress.get(key);
    }
    final bookmarks = <String, dynamic>{};
    for (final key in StorageService.bookmarks.keys) {
      bookmarks[key as String] = StorageService.bookmarks.get(key);
    }
    final notes = <String, dynamic>{};
    for (final key in StorageService.notes.keys) {
      notes[key as String] = StorageService.notes.get(key);
    }

    final payload = {
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'settings': _settings.load().toJson(),
      'meta': _progress.loadMeta().toJson(),
      'progress': progress,
      'bookmarks': bookmarks,
      'notes': notes,
      'history': _progress
          .loadHistory()
          .map((record) => record.toJson())
          .toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  Future<void> importJson(String raw) async {
    final decoded = jsonDecode(raw);
    if (decoded is! Map) {
      throw const FormatException('Invalid backup file');
    }
    final map = Map<String, dynamic>.from(decoded);
    if (map['settings'] is Map) {
      await _settings.save(
        AppSettings.fromJson(
          Map<dynamic, dynamic>.from(map['settings'] as Map),
        ),
      );
    }
    if (map['meta'] is Map) {
      await _progress.saveMeta(
        StudyMeta.fromJson(Map<dynamic, dynamic>.from(map['meta'] as Map)),
      );
    }
    if (map['progress'] is Map) {
      final progress = Map<String, dynamic>.from(map['progress'] as Map);
      for (final entry in progress.entries) {
        await StorageService.progress.put(entry.key, entry.value);
      }
    }
    if (map['bookmarks'] is Map) {
      final bookmarks = Map<String, dynamic>.from(map['bookmarks'] as Map);
      for (final entry in bookmarks.entries) {
        await StorageService.bookmarks.put(entry.key, entry.value);
      }
    }
    if (map['notes'] is Map) {
      final notes = Map<String, dynamic>.from(map['notes'] as Map);
      for (final entry in notes.entries) {
        await StorageService.notes.put(entry.key, entry.value);
      }
    }
  }

  Future<void> copyExportToClipboard() async {
    final json = await exportJson();
    await Clipboard.setData(ClipboardData(text: json));
  }
}

final backupServiceProvider = Provider<BackupService>((ref) {
  return BackupService(
    ref.watch(progressRepositoryProvider),
    ref.watch(settingsRepositoryProvider),
  );
});
