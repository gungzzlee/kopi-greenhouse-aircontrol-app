import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iqacs/providers/page_provider.dart';
import 'package:iqacs/screens/login_screen.dart';
import 'package:iqacs/screens/onboarding_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _DiskAssetBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    final file = File(key);
    if (await file.exists()) {
      final bytes = await file.readAsBytes();
      return ByteData.sublistView(bytes);
    }
    if (key == 'AssetManifest.bin') {
      final data =
          const StandardMessageCodec().encodeMessage(<String, Object?>{});
      return data!;
    }
    if (key == 'AssetManifest.json') {
      return ByteData.sublistView(Uint8List.fromList('{}'.codeUnits));
    }
    throw FlutterError('Asset not found: $key');
  }
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Future<void> pumpOnboarding(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    double textScale = 1.0,
  }) async {
    SharedPreferences.setMockInitialValues({'has_seen_onboarding': false});
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: _DiskAssetBundle(),
        child: ProviderScope(
          overrides: [
            selectedIndexOnboardingProvider.overrideWith((ref) => 0),
            pageControllerOnboardingProvider
                .overrideWith((ref) => PageController()),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ThemeData(splashFactory: InkRipple.splashFactory),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(textScale),
              ),
              child: child!,
            ),
            home: const OnboardingScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('renders all 3 slides and supports dot/button navigation',
      (tester) async {
    await pumpOnboarding(tester, size: const Size(390, 844));

    expect(find.text('Rawat Bibit Kopi\nLebih Terukur'), findsOneWidget);
    expect(find.text('Lewati'), findsOneWidget);
    expect(find.text('Lanjut'), findsOneWidget);

    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();

    expect(find.text('Pantau Iklim\nGreenhouse Langsung'), findsOneWidget);

    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();

    expect(find.text('Kenali Gejala\nDaun Sejak Dini'), findsOneWidget);
    expect(find.text('Mulai Sekarang'), findsOneWidget);

    // Jump back to slide 2 via dot indicator
    await tester.tap(find.bySemanticsLabel('Halaman 2 dari 3'));
    await tester.pumpAndSettle();
    expect(find.text('Pantau Iklim\nGreenhouse Langsung'), findsOneWidget);
  });

  testWidgets('no overflow on compact phone (360x640) with 1.3x font scale',
      (tester) async {
    await pumpOnboarding(
      tester,
      size: const Size(360, 640),
      textScale: 1.3,
    );

    expect(find.text('Rawat Bibit Kopi\nLebih Terukur'), findsOneWidget);

    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();
    expect(find.text('Pantau Iklim\nGreenhouse Langsung'), findsOneWidget);

    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();
    expect(find.text('Kenali Gejala\nDaun Sejak Dini'), findsOneWidget);
  });

  testWidgets('no overflow on tablet (768x1024)', (tester) async {
    await pumpOnboarding(tester, size: const Size(768, 1024));
    expect(find.text('Rawat Bibit Kopi\nLebih Terukur'), findsOneWidget);
  });

  testWidgets('Lewati persists flag and navigates to LoginScreen',
      (tester) async {
    await pumpOnboarding(tester);

    await tester.tap(find.text('Lewati'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 550));

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('has_seen_onboarding'), isTrue);
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
