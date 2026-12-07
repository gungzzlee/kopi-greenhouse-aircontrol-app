import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_otp_text_field/flutter_otp_text_field.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iqacs/functions/snackbar_func.dart';
import 'package:iqacs/providers/check_otp_provider.dart';
import 'package:iqacs/providers/forgot_password_provider.dart';
import 'package:iqacs/screens/reset_password.dart';
import 'package:iqacs/widgets/auth_widgets.dart';

class OtpVerificationScreen extends ConsumerStatefulWidget {
  final String noTelfon;

  const OtpVerificationScreen({super.key, required this.noTelfon});

  @override
  ConsumerState<OtpVerificationScreen> createState() =>
      _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends ConsumerState<OtpVerificationScreen> {
  String _otpCode = '';

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        ref.read(timerProvider.notifier).resetTimer();
      }
    });
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  Future<void> _resendCode() async {
    ref.read(timerProvider.notifier).resetTimer();
    try {
      ref.invalidate(resendOtpProvider(widget.noTelfon));
      final response =
          await ref.read(resendOtpProvider(widget.noTelfon).future);
      logger.d('Resend OTP Response: ${response.status}, ${response.message}');

      if (!mounted) return;
      if (response.status == 'success') {
        showSuccessSnackbar(context, response.message);
      } else {
        showErrorSnackbar(context, response.message);
      }
    } catch (error) {
      logger.d('Error saat resend OTP: $error');
      if (mounted) {
        showErrorSnackbar(
            context, 'Terjadi kesalahan saat mengirim ulang OTP: $error');
      }
    }
  }

  Future<void> _verifyOtp() async {
    FocusScope.of(context).unfocus();
    if (_otpCode.length != 4) {
      showErrorSnackbar(context, 'Mohon masukkan 4 digit kode OTP dengan lengkap.');
      return;
    }

    ref.read(loadingProvider.notifier).state = true;
    try {
      final otpParams = {'no_telfon': widget.noTelfon, 'otp': _otpCode};
      ref.invalidate(checkOtpProvider(otpParams));
      final response = await ref.read(
        checkOtpProvider(otpParams).future,
      );

      if (!mounted) return;
      if (response.status == 'success') {
        showSuccessSnackbar(context, response.message);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ResetPassword(noTelfon: widget.noTelfon),
          ),
        );
      } else {
        showErrorSnackbar(context, response.message);
      }
    } catch (error) {
      if (mounted) {
        showErrorSnackbar(context, 'Terjadi kesalahan: $error');
      }
    } finally {
      if (mounted) {
        ref.read(loadingProvider.notifier).state = false;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final remainingSeconds = ref.watch(timerProvider);
    final isLoading = ref.watch(loadingProvider);
    final canResendCode = remainingSeconds == 0;

    return AuthRecoveryScaffold(
      step: 2,
      icon: Icons.mark_chat_read_outlined,
      heading: 'Verifikasi Kode OTP',
      subtitle:
          'Masukkan 4 digit kode OTP yang telah dikirimkan ke nomor ${widget.noTelfon}.',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AuthFieldLabel(label: 'Kode Verifikasi (4 Digit)'),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final fieldWidth =
                  math.min(math.max((constraints.maxWidth - 36) / 4, 48.0), 68.0);
              return OtpTextField(
                numberOfFields: 4,
                keyboardType: TextInputType.number,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                margin: EdgeInsets.zero,
                fieldWidth: fieldWidth,
                fieldHeight: 60,
                borderWidth: 1.4,
                borderRadius: BorderRadius.circular(14),
                showFieldAsBox: true,
                filled: true,
                fillColor: AuthPalette.surface,
                borderColor: AuthPalette.border,
                enabledBorderColor: AuthPalette.border,
                focusedBorderColor: AuthPalette.forest,
                disabledBorderColor: AuthPalette.border,
                cursorColor: AuthPalette.forest,
                textStyle: GoogleFonts.bricolageGrotesque(
                  color: AuthPalette.ink,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
                onCodeChanged: (String code) {
                  setState(() {
                    _otpCode = code;
                  });
                },
                onSubmit: (String verificationCode) {
                  setState(() {
                    _otpCode = verificationCode;
                  });
                },
              );
            },
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  canResendCode
                      ? 'Belum menerima kode OTP?'
                      : 'Berlaku selama ${_formatTime(remainingSeconds)}',
                  style: GoogleFonts.poppins(
                    color: AuthPalette.inkMuted,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              TextButton(
                onPressed: canResendCode ? _resendCode : null,
                style: TextButton.styleFrom(
                  foregroundColor: AuthPalette.forest,
                  disabledForegroundColor:
                      AuthPalette.inkMuted.withValues(alpha: 0.45),
                  minimumSize: const Size(48, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
                child: Text(
                  'Kirim Ulang',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          AuthSubmitButton(
            label: 'Verifikasi Kode OTP',
            loadingLabel: 'Memverifikasi...',
            isLoading: isLoading,
            onTap: _verifyOtp,
          ),
        ],
      ),
    );
  }
}
