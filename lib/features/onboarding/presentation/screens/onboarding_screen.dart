import 'package:flutter/material.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/misc.dart';
import '../../../../core/widgets/sheets.dart';
import '../../../../l10n/app_localizations.dart';

/// Short first-run: welcome (with independence note) → optional target date.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.onFinish,
    required this.onPickTargetDate,
  });

  final VoidCallback onFinish;
  final VoidCallback onPickTargetDate;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next(int lastIndex) {
    if (_page >= lastIndex) {
      widget.onFinish();
      return;
    }
    _controller.nextPage(
      duration: AppMotion.duration(context, AppMotion.base),
      curve: AppMotion.standard,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;

    final pages = <_OnboardPage>[
      _OnboardPage(
        title: l.onboardTitle1,
        body: '${l.onboardBody1}\n\n${l.disclaimerBanner}',
        leading: const AppLogo(size: 72, radius: 18),
      ),
      _OnboardPage(
        icon: Icons.event_outlined,
        title: l.onboardTargetDateTitle,
        body: l.onboardTargetDateBody,
        actionLabel: l.countdownSetTarget,
        onAction: widget.onPickTargetDate,
      ),
    ];

    final isLast = _page == pages.length - 1;

    return Scaffold(
      backgroundColor: c.canvas,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(right: AppSpace.m),
                child: TextButton(
                  onPressed: widget.onFinish,
                  child: Text(l.actionSkip),
                ),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (i) => setState(() => _page = i),
                children: pages,
              ),
            ),
            _Dots(count: pages.length, index: _page),
            const Gap.l(),
            StickyActionBar(
              secondary: isLast
                  ? AppButton.ghost(
                      label: l.onboardTargetDateLater,
                      onPressed: widget.onFinish,
                      expand: true,
                    )
                  : null,
              child: AppButton.primary(
                label: isLast ? l.onboardStart : l.actionContinue,
                onPressed: () => _next(pages.length - 1),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardPage extends StatelessWidget {
  const _OnboardPage({
    required this.title,
    required this.body,
    this.icon,
    this.leading,
    this.actionLabel,
    this.onAction,
  }) : assert(icon != null || leading != null);

  final IconData? icon;
  final Widget? leading;
  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: context.pagePadding),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpace.maxReadingWidth,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              leading ??
                  Container(
                    width: 72,
                    height: 72,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: c.primarySoft,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, size: 32, color: c.primary),
                  ),
              const Gap.xl(),
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: context.text.titleXL,
                  textAlign: TextAlign.center,
                ),
              ),
              const Gap.m(),
              Text(
                body,
                style: context.text.body.copyWith(color: c.textSecondary),
                textAlign: TextAlign.center,
              ),
              if (actionLabel != null && onAction != null) ...[
                const Gap.xl(),
                AppButton.secondary(
                  label: actionLabel!,
                  onPressed: onAction,
                  expand: false,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: AppMotion.duration(context, AppMotion.fast),
            margin: const EdgeInsets.symmetric(horizontal: AppSpace.xs / 2),
            width: i == index ? 18 : 6,
            height: 6,
            decoration: BoxDecoration(
              color: i == index ? c.primary : c.separator,
              borderRadius: AppRadius.pillAll,
            ),
          ),
      ],
    );
  }
}

/// Splash shown while content loads. Deliberately quiet.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;
    return Scaffold(
      backgroundColor: c.canvas,
      body: Center(
        child: SplashMark(title: l.examName, year: l.examYear),
      ),
    );
  }
}
