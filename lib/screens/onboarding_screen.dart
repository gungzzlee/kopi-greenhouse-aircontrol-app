import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iqacs/providers/page_provider.dart';
import 'package:iqacs/screens/login_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ─── Daylight botanical palette (clean, unboxed, aligned with LoginScreen) ───
const _kCanvas = Color(0xFFFAFBF9);
const _kWash = Color(0xFFEAF2EC);
const _kForest = Color(0xFF1B6B3A);
const _kForestPressed = Color(0xFF14532D);
const _kInk = Color(0xFF132016);
const _kInkMuted = Color(0xFF526456);
const _kDotInactive = Color(0xFFD0DDD3);

class OnboardingModel {
  final String image;
  final String heading;
  final String body;
  final String textButton;

  const OnboardingModel({
    required this.image,
    required this.heading,
    required this.body,
    required this.textButton,
  });
}

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const List<OnboardingModel> _pages = [
    OnboardingModel(
      image: 'assets/images/onboarding/onboarding1.png',
      heading: 'Rawat Bibit Kopi\nLebih Terukur',
      body:
          'Catatan kondisi greenhouse, penyiraman, dan perkembangan bibit kopi tersusun rapi dalam satu tempat.',
      textButton: 'Lanjut',
    ),
    OnboardingModel(
      image: 'assets/images/onboarding/onboarding2.png',
      heading: 'Pantau Iklim\nGreenhouse Langsung',
      body:
          'Lihat pembacaan suhu dan kelembapan dari lapangan serta kendalikan pompa penyiram kapan pun dibutuhkan.',
      textButton: 'Lanjut',
    ),
    OnboardingModel(
      image: 'assets/images/onboarding/onboarding3.png',
      heading: 'Kenali Gejala\nDaun Sejak Dini',
      body:
          'Foto daun bibit untuk klasifikasi penyakit berbasis AI lengkap dengan riwayat diagnosa dan laporan.',
      textButton: 'Mulai Sekarang',
    ),
  ];

  late final PageController _pageCtrl;
  late final Future<bool> _onboardingFuture;

  Future<bool> _hasSeenOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('has_seen_onboarding') ?? false;
  }

  Future<void> _goToLogin(BuildContext ctx) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_seen_onboarding', true);
    if (ctx.mounted) {
      Navigator.pushReplacement(
        ctx,
        PageRouteBuilder(
          pageBuilder: (_, a1, a2) => const LoginScreen(title: 'Login | IQACS'),
          transitionDuration: const Duration(milliseconds: 450),
          transitionsBuilder: (_, a1, __, child) =>
              FadeTransition(opacity: a1, child: child),
        ),
      );
    }
  }

  void _jumpToPage(int index) {
    _pageCtrl.animateToPage(
      index,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void initState() {
    super.initState();
    _pageCtrl = ref.read(pageControllerOnboardingProvider);
    _onboardingFuture = _hasSeenOnboarding();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = ref.watch(selectedIndexOnboardingProvider);

    return FutureBuilder<bool>(
      future: _onboardingFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(backgroundColor: _kCanvas);
        }
        if (snapshot.hasData && snapshot.data == true) {
          return const LoginScreen(title: 'Login | IQACS');
        }

        final size = MediaQuery.of(context).size;
        final isCompact = size.height < 700;
        final horizontalPad = math.min(math.max(size.width * 0.07, 24.0), 40.0);
        final isLast = currentIndex == _pages.length - 1;

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: const SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            systemNavigationBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.dark,
            statusBarBrightness: Brightness.light,
          ),
          child: Scaffold(
            backgroundColor: _kCanvas,
            body: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Column(
                    children: [
                      // ── Top header (minimal brand mark + skip) ────────────
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          horizontalPad,
                          isCompact ? 8 : 16,
                          horizontalPad,
                          isCompact ? 4 : 8,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Image.asset(
                                  'assets/images/logo.png',
                                  width: 28,
                                  height: 28,
                                  fit: BoxFit.contain,
                                ),
                                const SizedBox(width: 9),
                                Text(
                                  'IQACS',
                                  style: GoogleFonts.bricolageGrotesque(
                                    color: _kInk,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                              ],
                            ),
                            AnimatedOpacity(
                              opacity: isLast ? 0.0 : 1.0,
                              duration: const Duration(milliseconds: 200),
                              child: IgnorePointer(
                                ignoring: isLast,
                                child: TextButton(
                                  onPressed: () => _goToLogin(context),
                                  style: TextButton.styleFrom(
                                    foregroundColor: _kInkMuted,
                                    minimumSize: const Size(48, 48),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: Text(
                                    'Lewati',
                                    style: GoogleFonts.poppins(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // ── Open unboxed slides ───────────────────────────────
                      Expanded(
                        child: PageView.builder(
                          controller: _pageCtrl,
                          itemCount: _pages.length,
                          physics: const BouncingScrollPhysics(),
                          onPageChanged: (i) {
                            ref
                                .read(selectedIndexOnboardingProvider.notifier)
                                .state = i;
                          },
                          itemBuilder: (ctx, i) {
                            return _OnboardingSlide(
                              page: _pages[i],
                              index: i,
                              horizontalPad: horizontalPad,
                              isCompact: isCompact,
                            );
                          },
                        ),
                      ),

                      // ── Single clean footer bar: dots left, CTA right ─────
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          horizontalPad,
                          isCompact ? 10 : 16,
                          horizontalPad,
                          isCompact ? 18 : 28,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _PageDots(
                              total: _pages.length,
                              currentIndex: currentIndex,
                              onSelect: _jumpToPage,
                            ),
                            const SizedBox(width: 16),
                            Flexible(
                              child: _ActionPillButton(
                                label: _pages[currentIndex].textButton,
                                onTap: () async {
                                  if (!isLast) {
                                    _jumpToPage(currentIndex + 1);
                                  } else {
                                    await _goToLogin(context);
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// ─── Open editorial slide (no outer card, no micro-badges) ────────────────────
class _OnboardingSlide extends StatelessWidget {
  final OnboardingModel page;
  final int index;
  final double horizontalPad;
  final bool isCompact;

  const _OnboardingSlide({
    required this.page,
    required this.index,
    required this.horizontalPad,
    required this.isCompact,
  });

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final headingSize = math.min(math.max(w * 0.074, 26.0), 33.0);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPad),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Open botanical illustration with subtle soft tonal backdrop
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: const Alignment(0.0, 0.05),
                        radius: 0.72,
                        colors: [
                          _kWash.withValues(alpha: 0.75),
                          _kCanvas.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: index == 1 ? 0 : 12,
                    vertical: isCompact ? 10 : 20,
                  ),
                  child: Image.asset(
                    page.image,
                    fit: BoxFit.contain,
                  )
                      .animate(key: ValueKey('img_$index'))
                      .fadeIn(duration: 380.ms, curve: Curves.easeOut)
                      .scale(
                        begin: const Offset(0.97, 0.97),
                        end: const Offset(1.0, 1.0),
                        duration: 420.ms,
                        curve: Curves.easeOutCubic,
                      ),
                ),
              ],
            ),
          ),

          SizedBox(height: isCompact ? 10 : 18),

          // Editorial headline
          Text(
            page.heading,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.bricolageGrotesque(
              color: _kInk,
              fontSize: headingSize,
              fontWeight: FontWeight.w700,
              height: 1.1,
              letterSpacing: -0.7,
            ),
          )
              .animate(key: ValueKey('head_$index'))
              .fadeIn(duration: 320.ms)
              .slideY(
                begin: 0.12,
                end: 0,
                duration: 360.ms,
                curve: Curves.easeOutCubic,
              ),

          SizedBox(height: isCompact ? 8 : 12),

          // Concise supporting copy
          Text(
            page.body,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              color: _kInkMuted,
              fontSize: math.min(math.max(w * 0.036, 13.5), 15.0),
              fontWeight: FontWeight.w400,
              height: 1.55,
            ),
          ).animate(key: ValueKey('body_$index')).fadeIn(
                delay: 60.ms,
                duration: 320.ms,
              ),

          SizedBox(height: isCompact ? 6 : 12),
        ],
      ),
    );
  }
}

// ─── Minimal interactive dot indicator ────────────────────────────────────────
class _PageDots extends StatelessWidget {
  final int total;
  final int currentIndex;
  final ValueChanged<int> onSelect;

  const _PageDots({
    required this.total,
    required this.currentIndex,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(total, (i) {
        final active = i == currentIndex;
        return Semantics(
          button: true,
          label: 'Halaman ${i + 1} dari $total',
          selected: active,
          child: InkWell(
            onTap: () => onSelect(i),
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              height: 48,
              child: Padding(
                padding: EdgeInsets.only(right: i < total - 1 ? 8 : 0),
                child: Center(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutCubic,
                    width: active ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(99),
                      color: active ? _kForest : _kDotInactive,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

// ─── Clean pill primary button ────────────────────────────────────────────────
class _ActionPillButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;

  const _ActionPillButton({
    required this.label,
    required this.onTap,
  });

  @override
  State<_ActionPillButton> createState() => _ActionPillButtonState();
}

class _ActionPillButtonState extends State<_ActionPillButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _pressed ? 0.975 : 1.0,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOutCubic,
      child: Material(
        color: _pressed ? _kForestPressed : _kForest,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          onTap: widget.onTap,
          onHighlightChanged: (v) => setState(() => _pressed = v),
          borderRadius: BorderRadius.circular(999),
          child: SizedBox(
            height: 52,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      widget.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
