import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_info.dart';
import 'screens/about_screen.dart';

class AboutPage extends ConsumerWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const AboutScreen(
      appVersion: AppInfo.versionLabel,
      contentVersion: AppInfo.contentVersion,
    );
  }
}
