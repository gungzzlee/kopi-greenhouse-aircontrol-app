import 'dart:math' as math;
import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iqacs/providers/input_provider.dart';
import 'package:iqacs/providers/login_provider.dart';
import 'package:iqacs/screens/forgot_password_screen.dart';
import 'package:iqacs/screens/page_screen.dart';
import 'package:iqacs/widgets/auth_widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginScreen extends ConsumerStatefulWidget {
  final String title;

  const LoginScreen({super.key, required this.title});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entryCtrl;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();

    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ));

    _entryCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );
    _fade = CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.04),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOutCubic),
    );
    _entryCtrl.forward();
    _checkLoginStatus();
  }

  @override
  void dispose() {
    _entryCtrl.dispose();
    super.dispose();
  }

  Future<void> _checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');
    if (token != null && token.isNotEmpty) {
      await ref.read(loginProvider.notifier).loginWithStoredToken(token);
      if (mounted && ref.read(loginProvider) is AsyncData) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const PageScreen()),
        );
      }
    }
  }

  Future<void> _handleLogin() async {
    FocusScope.of(context).unfocus();
    final phone = ref.read(phoneControllerProvider).text.trim();
    final password = ref.read(passwordControllerProvider).text;

    if (phone.isEmpty || password.isEmpty) {
      _showSnack('Nomor/username dan password tidak boleh kosong.');
      return;
    }

    await ref.read(loginProvider.notifier).login(phone, password);
    final resp = ref.read(loginProvider);

    if (resp.hasValue) {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const PageScreen()),
        );
      }
    } else if (resp.hasError) {
      String msg = resp.error.toString();
      if (msg.contains('Username pengguna tidak ditemukan')) {
        msg = 'Pengguna tidak ditemukan!';
      } else if (msg.contains('Password anda salah')) {
        msg = 'Password salah!';
      }
      if (mounted) _showSnack(msg);
    }
  }

  void _showSnack(String message) {
    final snackBar = SnackBar(
      elevation: 0,
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.transparent,
      content: AwesomeSnackbarContent(
        title: 'Kesalahan',
        message: message,
        contentType: ContentType.failure,
      ),
    );
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(snackBar);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isCompact = size.height < 680;
    final horizontalPad = math.min(math.max(size.width * 0.07, 24.0), 40.0);

    final phoneController = ref.watch(phoneControllerProvider);
    final passwordController = ref.watch(passwordControllerProvider);
    final loginResponse = ref.watch(loginProvider);
    final obscure = ref.watch(passwordVisibilityProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AuthPalette.canvas,
        resizeToAvoidBottomInset: true,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  horizontalPad,
                  isCompact ? 14 : 28,
                  horizontalPad,
                  24,
                ),
                child: SlideTransition(
                  position: _slide,
                  child: FadeTransition(
                    opacity: _fade,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Image.asset(
                              'assets/images/logo.png',
                              width: 34,
                              height: 34,
                              fit: BoxFit.contain,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'IQACS',
                              style: GoogleFonts.bricolageGrotesque(
                                color: AuthPalette.ink,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.3,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: isCompact ? 20 : 42),
                        Text(
                          'Masuk ke Akun\nGreenhouse Anda',
                          style: GoogleFonts.bricolageGrotesque(
                            color: AuthPalette.ink,
                            fontSize: math.min(
                                math.max(size.width * 0.078, 28.0), 34.0),
                            fontWeight: FontWeight.w700,
                            height: 1.1,
                            letterSpacing: -0.7,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Pantau sensor suhu, kendalikan penyiraman, dan periksa kesehatan bibit kopi Anda.',
                          style: GoogleFonts.poppins(
                            color: AuthPalette.inkMuted,
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            height: 1.55,
                          ),
                        ),
                        SizedBox(height: isCompact ? 20 : 36),
                        const AuthFieldLabel(label: 'Nomor Telepon / Username'),
                        const SizedBox(height: 8),
                        AuthTextField(
                          controller: phoneController,
                          hintText: 'contoh: 08xxxxxxxxxx',
                          keyboardType: TextInputType.text,
                          textInputAction: TextInputAction.next,
                          prefixIcon: Icons.person_outline_rounded,
                        ),
                        SizedBox(height: isCompact ? 16 : 20),
                        const AuthFieldLabel(label: 'Password'),
                        const SizedBox(height: 8),
                        AuthTextField(
                          controller: passwordController,
                          hintText: 'Masukkan password Anda',
                          keyboardType: TextInputType.visiblePassword,
                          textInputAction: TextInputAction.done,
                          obscureText: obscure,
                          prefixIcon: Icons.lock_outline_rounded,
                          suffixIcon: obscure
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          suffixLabel: obscure
                              ? 'Tampilkan password'
                              : 'Sembunyikan password',
                          onSuffixTap: () {
                            ref
                                .read(passwordVisibilityProvider.notifier)
                                .state = !obscure;
                          },
                          onSubmitted: (_) {
                            if (!loginResponse.isLoading) _handleLogin();
                          },
                        ),
                        const SizedBox(height: 6),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const ForgotPasswordScreen(),
                                ),
                              );
                            },
                            style: TextButton.styleFrom(
                              foregroundColor: AuthPalette.forest,
                              minimumSize: const Size(48, 48),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: Text(
                              'Lupa Password?',
                              style: GoogleFonts.poppins(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: isCompact ? 16 : 24),
                        AuthSubmitButton(
                          label: 'Masuk Akun',
                          loadingLabel: 'Masuk...',
                          isLoading: loginResponse.isLoading,
                          onTap: _handleLogin,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
