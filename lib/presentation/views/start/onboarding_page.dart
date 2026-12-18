import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/presentation/components/start/start_widgets.dart';

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.asset,
    required this.title,
    required this.description,
  });

  final String asset;
  final String title;
  final String description;
}

/// Three-step onboarding with illustrations, indicator, and skip action.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  static const _slides = [
    _OnboardingSlide(
      asset: 'assets/illustrations/onboarding-inbox.svg',
      title: 'Catat sebelum lupa',
      description:
          'Tulis judulnya dan simpan ke Inbox. Project, tanggal, dan prioritas bisa ditambahkan nanti.',
    ),
    _OnboardingSlide(
      asset: 'assets/illustrations/onboarding-plan.svg',
      title: 'Rencanakan harimu',
      description:
          'Atur kapan task mau dikerjakan dan kapan harus selesai. Dua tanggal itu bisa berbeda.',
    ),
    _OnboardingSlide(
      asset: 'assets/illustrations/onboarding-progress.svg',
      title: 'Lihat progresmu',
      description:
          'Centang pekerjaan yang selesai dan jadwalkan pengingat untuk hal yang perlu ditindaklanjuti',
    ),
  ];

  final PageController _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_index == _slides.length - 1) {
      context.go('/welcome');
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
    );
  }

  void _previous() {
    if (_index == 0) return;
    _controller.previousPage(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
    );
  }

  void _skip() => context.go('/welcome');

  @override
  Widget build(BuildContext context) {
    final lastPage = _index == _slides.length - 1;
    return Scaffold(
      backgroundColor: DaylineColors.canvas,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: StartNavigation(
                onBack: _index > 0 ? _previous : null,
                onSkip: _skip,
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _slides.length,
                onPageChanged: (index) => setState(() => _index = index),
                itemBuilder: (context, index) => _OnboardingContent(
                  slide: _slides[index],
                  index: index,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: StartFooterActions(
                primaryLabel: lastPage ? 'Mulai' : 'Lanjut',
                onPrimary: _next,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingContent extends StatelessWidget {
  const _OnboardingContent({required this.slide, required this.index});

  final _OnboardingSlide slide;
  final int index;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final available = constraints.maxWidth - 32;
        final width = available < 320 ? available : 320.0;
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset(
                    slide.asset,
                    width: width,
                    height: width * 260 / 320,
                    fit: BoxFit.contain,
                    semanticsLabel: slide.title,
                  ),
                  const SizedBox(height: 28),
                  Text(
                    slide.title,
                    textAlign: TextAlign.center,
                    style: DaylineTypography.title.copyWith(
                      color: DaylineColors.heading,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    slide.description,
                    textAlign: TextAlign.center,
                    style: DaylineTypography.body.copyWith(
                      color: DaylineColors.muted,
                    ),
                  ),
                  const SizedBox(height: 20),
                  StartPageIndicator(count: 3, index: index),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
