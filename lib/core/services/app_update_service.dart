import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../config/app_info.dart';

/// Remote requirement returned when the installed app is below `min_version`.
class UpdateRequirement {
  const UpdateRequirement({
    required this.currentVersion,
    required this.minVersion,
    required this.storeUrl,
    required this.message,
  });

  final String currentVersion;
  final String minVersion;
  final String storeUrl;
  final String message;
}

/// Returns true when [current] is strictly older than [minimum].
///
/// Compares dotted integer segments (`major.minor.patch`) and ignores any
/// `+build` suffix.
bool isVersionOutdated(String current, String minimum) {
  final a = _parseVersion(current);
  final b = _parseVersion(minimum);
  final len = a.length > b.length ? a.length : b.length;
  for (var i = 0; i < len; i++) {
    final av = i < a.length ? a[i] : 0;
    final bv = i < b.length ? b[i] : 0;
    if (av < bv) return true;
    if (av > bv) return false;
  }
  return false;
}

List<int> _parseVersion(String raw) {
  final core = raw.trim().split('+').first.split('-').first;
  if (core.isEmpty) return const [0];
  return core
      .split('.')
      .map((part) => int.tryParse(part.trim()) ?? 0)
      .toList(growable: false);
}

/// Checks a lightweight hosted JSON file for a compulsory minimum app version.
///
/// Fails open (returns `null`) when offline or on any network/parse error so
/// offline learners are never locked out.
abstract final class AppUpdateService {
  static Future<UpdateRequirement?> checkForRequiredUpdate({
    String currentVersion = AppInfo.versionName,
    String url = AppInfo.versionCheckUrl,
  }) async {
    if (kIsWeb) return null;
    if (!Platform.isAndroid && !Platform.isIOS) return null;

    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 5);
    try {
      final uri = Uri.parse(url);
      final req = await client
          .getUrl(uri)
          .timeout(const Duration(seconds: 5));
      req.headers.set(HttpHeaders.cacheControlHeader, 'no-cache');
      final res = await req.close().timeout(const Duration(seconds: 5));
      if (res.statusCode != HttpStatus.ok) return null;

      final body = await res
          .transform(utf8.decoder)
          .join()
          .timeout(const Duration(seconds: 5));
      final decoded = jsonDecode(body);
      if (decoded is! Map<String, dynamic>) return null;

      final minVersion = (decoded['min_version'] as String?)?.trim() ?? '';
      if (minVersion.isEmpty) return null;
      if (!isVersionOutdated(currentVersion, minVersion)) return null;

      final storeUrl = Platform.isIOS
          ? ((decoded['ios_url'] as String?)?.trim().isNotEmpty == true
              ? (decoded['ios_url'] as String).trim()
              : AppInfo.iosStoreUrl)
          : ((decoded['android_url'] as String?)?.trim().isNotEmpty == true
              ? (decoded['android_url'] as String).trim()
              : AppInfo.androidStoreUrl);

      final message =
          (decoded['message'] as String?)?.trim().isNotEmpty == true
              ? (decoded['message'] as String).trim()
              : 'A new version of IELTS Learning 2027 is available. Please update to continue.';

      return UpdateRequirement(
        currentVersion: currentVersion,
        minVersion: minVersion,
        storeUrl: storeUrl,
        message: message,
      );
    } catch (_) {
      // Offline or unreachable — never block the user.
      return null;
    } finally {
      client.close(force: true);
    }
  }
}
