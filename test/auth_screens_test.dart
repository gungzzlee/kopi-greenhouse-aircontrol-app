import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iqacs/providers/check_otp_provider.dart';
import 'package:iqacs/providers/forgot_password_provider.dart';
import 'package:iqacs/providers/input_provider.dart';
import 'package:iqacs/providers/page_provider.dart';
import 'package:iqacs/screens/forgot_password_screen.dart';
import 'package:iqacs/screens/login_screen.dart';
import 'package:iqacs/screens/onboarding_screen.dart';
import 'package:iqacs/screens/otp_verification_screen.dart';
import 'package:iqacs/screens/reset_password.dart';
import 'package:iqacs/screens/splash_screen.dart';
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

  Future<void> pumpScreen(
    WidgetTester tester,
    Widget screen, {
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
            phoneControllerProvider
                .overrideWith((ref) => TextEditingController()),
            passwordControllerProvider
                .overrideWith((ref) => TextEditingController()),
            passwordVisibilityProvider.overrideWith((ref) => true),
            loadingProvider.overrideWith((ref) => false),
            timerProvider.overrideWith((ref) => TimerNotifier()),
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
            home: screen,
          ),
        ),
      ),
    );
  }

  testWidgets(
      'SplashScreen renders without Masuk button and auto-navigates to OnboardingScreen',
      (tester) async {
    await pumpScreen(tester, const SplashScreen());
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('IQACS'), findsOneWidget);
    expect(find.text('Greenhouse\nBibit Kopi.'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.text('Masuk'), findsNothing);

    await tester.pump(const Duration(milliseconds: 2400));
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsOneWidget);
  });

  testWidgets('LoginScreen renders and navigates to ForgotPasswordScreen',
      (tester) async {
    await pumpScreen(
      tester,
      const LoginScreen(title: 'Login | IQACS'),
      size: const Size(360, 640),
      textScale: 1.3,
    );
    await tester.pumpAndSettle();

    expect(find.text('Masuk ke Akun\nGreenhouse Anda'), findsOneWidget);
    expect(find.text('Nomor Telepon / Username'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Lupa Password?'), findsOneWidget);
    expect(find.text('Masuk Akun'), findsOneWidget);

    await tester.ensureVisible(find.text('Lupa Password?'));
    await tester.tap(find.text('Lupa Password?'));
    await tester.pumpAndSettle();

    expect(find.byType(ForgotPasswordScreen), findsOneWidget);
  });

  testWidgets('ForgotPasswordScreen renders cleanly on compact 1.3x scale',
      (tester) async {
    await pumpScreen(
      tester,
      const ForgotPasswordScreen(),
      size: const Size(360, 640),
      textScale: 1.3,
    );
    await tester.pumpAndSettle();

    expect(find.text('Lupa Password'), findsOneWidget);
    expect(find.text('1/3'), findsOneWidget);
    expect(find.text('Kirim Kode OTP'), findsOneWidget);
  });

  testWidgets('OtpVerificationScreen renders cleanly on compact 1.3x scale',
      (tester) async {
    await pumpScreen(
      tester,
      const OtpVerificationScreen(noTelfon: '081234567890'),
      size: const Size(360, 640),
      textScale: 1.3,
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Verifikasi Kode OTP'), findsNWidgets(2));
    expect(find.text('2/3'), findsOneWidget);
    expect(find.text('Kirim Ulang'), findsOneWidget);
  });

  testWidgets('ResetPassword renders cleanly with obscured inputs',
      (tester) async {
    await pumpScreen(
      tester,
      const ResetPassword(noTelfon: '081234567890'),
      size: const Size(360, 640),
      textScale: 1.3,
    );
    await tester.pumpAndSettle();

    expect(find.text('Buat Password Baru'), findsOneWidget);
    expect(find.text('3/3'), findsOneWidget);
    expect(find.text('Password Baru'), findsOneWidget);
    expect(find.text('Konfirmasi Password'), findsOneWidget);
    expect(find.text('Simpan Perubahan'), findsOneWidget);

    // Password fields should be obscured by default and toggleable
    final textFields =
        tester.widgetList<TextField>(find.byType(TextField)).toList();
    expect(textFields.length, 2);
    expect(textFields[0].obscureText, isTrue);
    expect(textFields[1].obscureText, isTrue);

    await tester.tap(find.byIcon(Icons.visibility_off_outlined).first);
    await tester.pump();
    final updatedFields =
        tester.widgetList<TextField>(find.byType(TextField)).toList();
    expect(updatedFields[0].obscureText, isFalse);
    expect(updatedFields[1].obscureText, isTrue);
  });
}
