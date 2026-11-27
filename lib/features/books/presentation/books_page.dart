import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/config/ad_config.dart';
import '../../../core/config/premium_access.dart';
import '../../../core/providers/providers.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../ads/presentation/unlock_ad_sheet.dart';

class IeltsBookChapter {
  const IeltsBookChapter({required this.heading, required this.body});
  final String heading;
  final String body;
}

class IeltsBook {
  const IeltsBook({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.tag,
    required this.coverColor,
    required this.icon,
    this.chapters = const [],
    this.url,
  });

  final String id;
  final String title;
  final String subtitle;
  final String tag;
  final Color coverColor;
  final IconData icon;
  final List<IeltsBookChapter> chapters;

  /// When set, the book is an official PDF/page that opens in the browser.
  final String? url;
}

/// Official, free IELTS PDFs and practice pages from the test owners
/// (British Council, IDP, Cambridge). Opened in the browser, not copied.
const kOfficialBooks = <IeltsBook>[
  IeltsBook(
    id: 'bc_free_mock_tests',
    title: 'British Council Free Mock Tests',
    subtitle: 'Past-paper style tests with answer keys',
    tag: 'OFFICIAL',
    coverColor: Color(0xFF00857C),
    icon: Icons.quiz_rounded,
    url:
        'https://takeielts.britishcouncil.org/prepare/ielts-free-practice-mock-tests',
  ),
  IeltsBook(
    id: 'bc_listening_samples',
    title: 'IELTS Listening Sample Tasks',
    subtitle: 'Official PDF with recordings & tapescripts',
    tag: 'OFFICIAL PDF',
    coverColor: Color(0xFF00857C),
    icon: Icons.headphones_rounded,
    url:
        'https://takeielts.britishcouncil.org/sites/default/files/%5Bdownloads%5D/ielts-listening-sample-tasks-2023.pdf',
  ),
  IeltsBook(
    id: 'bc_speaking_samples',
    title: 'IELTS Speaking Sample Tasks',
    subtitle: 'Official PDF: Parts 1, 2 & 3 examples',
    tag: 'OFFICIAL PDF',
    coverColor: Color(0xFF00857C),
    icon: Icons.record_voice_over_rounded,
    url:
        'https://takeielts.britishcouncil.org/gb/sites/site-gb/files/%5Bdownloads%5D/ielts-speaking-sample-tasks-2023.pdf',
  ),
  IeltsBook(
    id: 'idp_practice_tests',
    title: 'IDP Free IELTS Practice Tests',
    subtitle: 'Official reading & writing practice',
    tag: 'OFFICIAL',
    coverColor: Color(0xFF0F6E56),
    icon: Icons.fact_check_rounded,
    url: 'https://ielts.idp.com/prepare/all-test-types/all-skills/practice-test',
  ),
  IeltsBook(
    id: 'cambridge_gt_writing',
    title: 'Cambridge GT Writing Task 1 Notes',
    subtitle: 'Official teacher notes & letter layout PDF',
    tag: 'OFFICIAL PDF',
    coverColor: Color(0xFF0B5D96),
    icon: Icons.mail_outline_rounded,
    url:
        'https://www.cambridgeenglish.org/images/ielts-general-training-writing-task-1.pdf',
  ),
];

/// Study books written in-app plus the official free PDFs.
List<IeltsBook> get kAllIeltsBooks => [...kIeltsBooks, ...kOfficialBooks];

/// True when [book] still needs a rewarded ad (1-hour unlock) to open.
bool isIeltsBookLocked(WidgetRef ref, IeltsBook book) {
  final ads = ref.watch(adServiceProvider);
  final purchased = ref.watch(premiumServiceProvider).purchasedPremium;
  return PremiumAccess.isAdLockedContent(
    purchasedPremium: purchased,
    temporarilyUnlocked: ads.isContentUnlocked(AdConfig.bookId(book.id)),
  );
}

const kIeltsBooks = <IeltsBook>[
  IeltsBook(
    id: 'reading_mastery',
    title: 'IELTS Reading Mastery',
    subtitle: 'Band 7–9 Strategies & Question Types',
    tag: 'READING',
    coverColor: Color(0xFF0F75BC),
    icon: Icons.menu_book_rounded,
    chapters: [
      IeltsBookChapter(
        heading: '1. Skimming & Scanning in 60 Minutes',
        body:
            'IELTS Reading gives you 60 minutes for 3 passages and 40 questions — with no extra transfer time. Spend 15 minutes on Passage 1, 20 minutes on Passage 2, and 25 minutes on Passage 3.\n\n'
            '• Read the title, subtitle, and first sentence of each paragraph first to map the passage.\n'
            '• Never read every word before looking at the questions.\n'
            '• Underline names, dates, numbers, and technical nouns — they are your fastest anchors.',
      ),
      IeltsBookChapter(
        heading: '2. True / False / Not Given',
        body:
            '• TRUE: The passage agrees with the statement using synonyms or paraphrase.\n'
            '• FALSE: The passage directly contradicts the statement (opposite meaning).\n'
            '• NOT GIVEN: The information is missing or you would have to guess.\n\n'
            'Watch out for extreme qualifiers such as "always", "only", "never", and "all" — they frequently turn a statement into FALSE.',
      ),
      IeltsBookChapter(
        heading: '3. Matching Headings & Summary Completion',
        body:
            'For Matching Headings, focus on the main idea of the whole paragraph — not a single repeated word. Cross off headings as you confirm them.\n\n'
            'For Summary Completion, check the word limit ("NO MORE THAN TWO WORDS AND/OR A NUMBER") and predict the grammar (noun, verb, adjective) before scanning.',
      ),
    ],
  ),
  IeltsBook(
    id: 'listening_guide',
    title: 'IELTS Listening Guide',
    subtitle: 'Parts 1–4 & Distractor Traps',
    tag: 'LISTENING',
    coverColor: Color(0xFF0B5D96),
    icon: Icons.headphones_rounded,
    chapters: [
      IeltsBookChapter(
        heading: '1. Structure of the 4 Listening Parts',
        body:
            '• Part 1: Everyday dialogue (bookings, forms, numbers, spelling).\n'
            '• Part 2: Everyday monologue (tours, facilities, maps).\n'
            '• Part 3: Academic discussion between 2–4 students and a tutor.\n'
            '• Part 4: University lecture monologue (no break in the middle).\n\n'
            'Use the 30-second preview time to underline keywords and predict whether each gap needs a name, date, price, or noun.',
      ),
      IeltsBookChapter(
        heading: '2. Beating Distractor Traps',
        body:
            'Speakers regularly mention one answer and then correct themselves: "We used to close at six, but this term we stay open until nine."\n\n'
            'Listen for pivot words: "however", "actually", "sorry, I meant", "originally", and "instead". Never stop listening the moment you hear the first number.',
      ),
      IeltsBookChapter(
        heading: '3. Map & Diagram Labelling',
        body:
            'Before the audio starts, locate the entrance and compass directions (North, South, East, West). Follow the speaker\'s route with your finger and listen for phrases like "directly opposite", "just past", "on the far side", and "adjacent to".',
      ),
    ],
  ),
  IeltsBook(
    id: 'writing_handbook',
    title: 'Writing Task 1 & 2 Handbook',
    subtitle: 'Band 8 Essay & Report Blueprints',
    tag: 'WRITING',
    coverColor: Color(0xFF1565A8),
    icon: Icons.edit_note_rounded,
    chapters: [
      IeltsBookChapter(
        heading: '1. The 4 Scoring Criteria (25% Each)',
        body:
            '• Task Achievement / Response: Answer every part of the prompt with a clear position or overview.\n'
            '• Coherence & Cohesion: Clear paragraphing, logical progression, and natural linking words.\n'
            '• Lexical Resource: Precise collocations and paraphrase without forced rare words.\n'
            '• Grammatical Range & Accuracy: Mix of simple, compound, and complex sentences with low error rates.',
      ),
      IeltsBookChapter(
        heading: '2. Academic Task 1 & GT Letters',
        body:
            'Academic Task 1 (150+ words, 20 min): Paragraph 1 paraphrases the chart; Paragraph 2 gives the Overview (highest, lowest, main trend — no specific numbers); Paragraphs 3–4 group key data comparisons.\n\n'
            'General Training Task 1: Match the tone (Formal: Dear Sir/Madam → Yours faithfully; Semi-formal: Dear Mr. Sharma → Yours sincerely; Informal: Dear Alex → Best wishes) and cover all 3 bullet points.',
      ),
      IeltsBookChapter(
        heading: '3. Task 2 Essay 4-Paragraph Formula',
        body:
            'Task 2 carries double the weight of Task 1 (250+ words, 40 min):\n'
            '1. Introduction: Paraphrase topic + clear thesis statement.\n'
            '2. Body 1: Topic sentence → Explanation → Specific example.\n'
            '3. Body 2: Second main idea or counter-view → Explanation → Example.\n'
            '4. Conclusion: Restate position + final summary thought (no brand-new arguments).',
      ),
    ],
  ),
  IeltsBook(
    id: 'speaking_cue_cards',
    title: 'Speaking Band 8 Cue Cards',
    subtitle: 'Parts 1, 2 & 3 Model Frameworks',
    tag: 'SPEAKING',
    coverColor: Color(0xFF0E7C9E),
    icon: Icons.record_voice_over_rounded,
    chapters: [
      IeltsBookChapter(
        heading: '1. Part 1: Natural Extended Answers',
        body:
            'Avoid one-word answers. Use the 3-step formula: Direct Answer + Reason + Short Example (2–3 sentences).\n\n'
            'Example: "Do you enjoy cooking?" → "Yes, I really enjoy it, mainly because it helps me unwind after studying. Last weekend I cooked a traditional Nepali dal bhat for my friends."',
      ),
      IeltsBookChapter(
        heading: '2. Part 2: The 2-Minute Cue Card',
        body:
            'You get 1 minute to make notes and 2 minutes to speak. Structure your notes around Past → Present → Future or Context → Story → Reflection so you never run out of ideas at 60 seconds.\n\n'
            'Speak at a steady, natural pace. Self-correcting briefly is fine and does not hurt your Fluency score.',
      ),
      IeltsBookChapter(
        heading: '3. Part 3: Abstract Discussion',
        body:
            'Part 3 tests your ability to compare, speculate, and evaluate. Use Band 7–8 openers:\n'
            '• "From my perspective, the main shift has been…"\n'
            '• "While X brings clear benefits, it can also lead to…"\n'
            '• "Looking ahead, I imagine that…"',
      ),
    ],
  ),
  IeltsBook(
    id: 'vocab_500',
    title: '500 Essential IELTS Words',
    subtitle: 'High-Frequency Academic Collocations',
    tag: 'VOCABULARY',
    coverColor: Color(0xFF1A5276),
    icon: Icons.auto_stories_rounded,
    chapters: [
      IeltsBookChapter(
        heading: '1. Environment & Urbanisation',
        body:
            '• Renewable energy sources (नवीकरणीय ऊर्जा स्रोत)\n'
            '• Carbon footprint / greenhouse emissions\n'
            '• Rapid urbanisation & traffic congestion\n'
            '• Sustainable infrastructure & green spaces\n'
            '• Biodiversity loss & habitat destruction',
      ),
      IeltsBookChapter(
        heading: '2. Education & Technology',
        body:
            '• Academic attainment & lifelong learning\n'
            '• Digital literacy & remote collaboration\n'
            '• Artificial intelligence & automation\n'
            '• Critical thinking & problem-solving skills\n'
            '• Bridging the digital divide',
      ),
      IeltsBookChapter(
        heading: '3. Band 8 Linking & Paraphrasing',
        body:
            '• Contrast: However, Nevertheless, Whereas, In contrast\n'
            '• Addition: Furthermore, Moreover, In addition\n'
            '• Cause & Effect: Consequently, Therefore, As a result\n'
            '• Concession: Although, Even though, Despite + noun\n'
            '• Conclusion: In conclusion, To summarise, On balance',
      ),
    ],
  ),
];

/// Full bookshelf page showing all 5 IELTS Study Books with front covers.
class BooksPage extends ConsumerWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(adUnlockEpochProvider);

    return AppScaffold(
      title: 'IELTS Study Books',
      leadingStyle: AppBarLeading.back,
      child: GridView.builder(
        padding: const EdgeInsets.only(top: AppSpace.s, bottom: AppSpace.xxl),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: AppSpace.m,
          mainAxisSpacing: AppSpace.m,
          childAspectRatio: 0.68,
        ),
        itemCount: kAllIeltsBooks.length,
        itemBuilder: (context, index) {
          final book = kAllIeltsBooks[index];
          final locked = isIeltsBookLocked(ref, book);
          return BookCoverCard(
            book: book,
            locked: locked,
            onTap: () => openIeltsBook(context, ref, book),
          );
        },
      ),
    );
  }
}

/// Checks 1-hour rewarded-ad lock for [book] and opens the reader if unlocked.
Future<void> openIeltsBook(
  BuildContext context,
  WidgetRef ref,
  IeltsBook book,
) async {
  final ads = ref.read(adServiceProvider);
  final purchased = ref.read(premiumServiceProvider).purchasedPremium;
  final contentId = AdConfig.bookId(book.id);
  // Lock check uses read (not watch) because this runs on tap.
  final locked = PremiumAccess.isAdLockedContent(
    purchasedPremium: purchased,
    temporarilyUnlocked: ads.isContentUnlocked(contentId),
  );
  if (locked) {
    final unlocked = await showAdUnlockSheet(
      context: context,
      ref: ref,
      contentId: contentId,
      contentTitle: book.title,
    );
    if (!unlocked || !context.mounted) return;
  }
  if (!context.mounted) return;
  final url = book.url;
  if (url != null) {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    return;
  }
  await Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => _BookReaderPage(book: book),
    ),
  );
}

/// Visual book front cover card with spine accent, tag, title, and lock badge.
class BookCoverCard extends StatelessWidget {
  const BookCoverCard({
    super.key,
    required this.book,
    required this.locked,
    required this.onTap,
  });

  final IeltsBook book;
  final bool locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.lgAll,
        side: BorderSide(color: c.separator),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Container(
                color: book.coverColor,
                child: Stack(
                  children: [
                    // Subtle left book-spine strip
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      width: 10,
                      child: Container(
                        color: Colors.black.withValues(alpha: 0.18),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.18),
                                    borderRadius: AppRadius.pillAll,
                                  ),
                                  child: Text(
                                    book.tag,
                                    style: context.text.caption.copyWith(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                locked
                                    ? Icons.lock_outline_rounded
                                    : Icons.lock_open_rounded,
                                size: 15,
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                            ],
                          ),
                          Flexible(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  book.icon,
                                  size: 22,
                                  color: Colors.white.withValues(alpha: 0.92),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  book.title,
                                  style: context.text.bodyStrong.copyWith(
                                    color: Colors.white,
                                    height: 1.15,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    book.subtitle,
                    style: context.text.caption.copyWith(
                      color: c.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    locked
                        ? 'Watch ad · 1 hr'
                        : book.url != null
                            ? 'Official · opens in browser'
                            : '${book.chapters.length} chapters',
                    style: context.text.caption.copyWith(
                      color: locked ? c.primary : c.success,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookReaderPage extends StatefulWidget {
  const _BookReaderPage({required this.book});

  final IeltsBook book;

  @override
  State<_BookReaderPage> createState() => _BookReaderPageState();
}

class _BookReaderPageState extends State<_BookReaderPage> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final chapters = widget.book.chapters;
    final current = chapters[_page];

    return AppScaffold(
      title: widget.book.title,
      leadingStyle: AppBarLeading.back,
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: AppSpace.m),
              children: [
                Text(
                  'Chapter ${_page + 1} of ${chapters.length}',
                  style: context.text.caption.copyWith(
                    color: c.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Gap.xs(),
                Text(current.heading, style: context.text.title),
                const Gap.base(),
                Container(
                  padding: const EdgeInsets.all(AppSpace.base),
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: AppRadius.lgAll,
                    border: Border.all(color: c.separator),
                  ),
                  child: Text(
                    current.body,
                    style: context.text.body.copyWith(height: 1.6),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.base, top: AppSpace.s),
            child: Row(
              children: [
                Expanded(
                  child: AppButton.secondary(
                    label: 'Previous',
                    onPressed: _page > 0 ? () => setState(() => _page--) : null,
                  ),
                ),
                const SizedBox(width: AppSpace.m),
                Expanded(
                  child: AppButton.primary(
                    label: _page < chapters.length - 1 ? 'Next chapter' : 'Done',
                    onPressed: () {
                      if (_page < chapters.length - 1) {
                        setState(() => _page++);
                      } else {
                        Navigator.of(context).pop();
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
