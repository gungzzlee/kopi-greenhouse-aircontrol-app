import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iqacs/screens/onboarding_screen.dart';

const _kDeepForest = Color(0xFF0D1D12);

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fadeIn;
  late final Animation<Offset> _slideUp;
  late final Animation<double> _progress;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();

    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    const splashOverlay = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    );
    SystemChrome.setSystemUIOverlayStyle(splashOverlay);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) SystemChrome.setSystemUIOverlayStyle(splashOverlay);
    });

    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    );
    _fadeIn = CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.0, 0.24, curve: Curves.easeOut),
    );
    _slideUp = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.0, 0.32, curve: Curves.easeOutCubic),
    ));
    _progress = CurvedAnimation(
      parent: _ctrl,
      curve: Curves.easeInOut,
    );

    _ctrl.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _navigate();
      }
    });
    _ctrl.forward();
  }

  void _navigate() {
    if (!mounted || _navigated) return;
    _navigated = true;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, a1, a2) => const OnboardingScreen(),
        transitionDuration: const Duration(milliseconds: 500),
        transitionsBuilder: (context, a1, a2, child) {
          return FadeTransition(
            opacity: CurvedAnimation(parent: a1, curve: Curves.easeOut),
            child: child,
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final horizontalPad = math.min(math.max(size.width * 0.075, 24.0), 40.0);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: _kDeepForest,
        body: Stack(
          fit: StackFit.expand,
          children: [
            // Full-bleed coffee farm photography
            Image.asset(
              'assets/images/splash/splash.jpg',
              fit: BoxFit.cover,
              alignment: const Alignment(0, -0.2),
            ),

            // Editorial dark botanical gradient scrim for high-contrast legibility
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xAD0D1D12),
                    Color(0x280D1D12),
                    Color(0xBF0D1D12),
                    Color(0xFA0D1D12),
                  ],
                  stops: [0.0, 0.34, 0.66, 1.0],
                ),
              ),
            ),

            // Foreground identity & loading progress
            SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  horizontalPad,
                  20,
                  horizontalPad,
                  28,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Subtle brand mark top-left
                    FadeTransition(
                      opacity: _fadeIn,
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: Image.asset(
                              'assets/images/logo.png',
                              fit: BoxFit.contain,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'IQACS',
                            style: GoogleFonts.bricolageGrotesque(
                              color: Colors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.2,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const Spacer(),

                    // Editorial headline & tagline
                    SlideTransition(
                      position: _slideUp,
                      child: FadeTransition(
                        opacity: _fadeIn,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Greenhouse\nBibit Kopi.',
                              style: GoogleFonts.bricolageGrotesque(
                                color: Colors.white,
                                fontSize: math.min(
                                    math.max(size.width * 0.1, 34.0), 44.0),
                                fontWeight: FontWeight.w700,
                                height: 1.06,
                                letterSpacing: -0.9,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Pemantauan iklim mikro dan kesehatan daun bibit kopi dalam satu kendali.',
                              style: GoogleFonts.poppins(
                                color: Colors.white.withValues(alpha: 0.82),
                                fontSize: 14.5,
                                fontWeight: FontWeight.w400,
                                height: 1.55,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 26),

                    // Quiet loading progress line
                    FadeTransition(
                      opacity: _fadeIn,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: AnimatedBuilder(
                          animation: _progress,
                          builder: (context, _) {
                            return LinearProgressIndicator(
                              value: _progress.value,
                              minHeight: 3,
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.2),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                  Colors.white),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
