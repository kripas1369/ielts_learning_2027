import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import 'screens/data_screens.dart';

class SourcesPage extends ConsumerWidget {
  const SourcesPage({super.key});

  /// Learning references — not official exam papers.
  static const sources = <SourceLink>[
    SourceLink(
      title: 'IELTS Official (ielts.org)',
      description: 'Official IELTS test format, band descriptors, and rules',
      url: 'https://ielts.org/',
    ),
    SourceLink(
      title: 'British Council — Take IELTS',
      description: 'Academic and General Training exam dates and test-day guide',
      url: 'https://takeielts.britishcouncil.org/',
    ),
    SourceLink(
      title: 'IDP IELTS',
      description: 'Official IELTS partner information and preparation overview',
      url: 'https://ielts.idp.com/',
    ),
    SourceLink(
      title: 'IELTS Learning 2027',
      description:
          'Independent IELTS practice material with English and Nepali explanations',
      url: 'https://kripas1369.github.io/ielts-learning-2027-legal/privacy.html',
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SourcesScreen(
      sources: sources,
      onOpenUrl: (url) async {
        final uri = Uri.parse(url);
        final launched = await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );
        if (!launched && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(url)),
          );
        }
      },
    );
  }
}
