import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iqacs/functions/snackbar_func.dart';
import 'package:iqacs/providers/forgot_password_provider.dart';
import 'package:iqacs/screens/otp_verification_screen.dart';
import 'package:iqacs/widgets/auth_widgets.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  late final TextEditingController phoneController;

  @override
  void initState() {
    super.initState();
    phoneController = TextEditingController();
  }

  @override
  void dispose() {
    phoneController.dispose();
    super.dispose();
  }

  Future<void> _submitPhone() async {
    FocusScope.of(context).unfocus();
    final phoneNumber = phoneController.text.trim();

    if (phoneNumber.isEmpty) {
      showErrorSnackbar(context, 'Nomor telepon tidak boleh kosong.');
      return;
    }

    ref.read(loadingProvider.notifier).state = true;

    try {
      ref.invalidate(forgotPasswordProvider(phoneNumber));
      final forgotPasswordResponse =
          await ref.read(forgotPasswordProvider(phoneNumber).future);

      if (!mounted) return;
      if (forgotPasswordResponse.status == 'success') {
        showSuccessSnackbar(context, 'OTP berhasil dikirim via WhatsApp!');
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => OtpVerificationScreen(noTelfon: phoneNumber),
              ),
            );
          }
        });
      } else {
        showErrorSnackbar(context, forgotPasswordResponse.message);
      }
    } catch (e) {
      if (!mounted) return;
      if (e is DioException) {
        if (e.response?.statusCode == 302) {
          showErrorSnackbar(context, 'Sedang dialihkan, silakan coba lagi.');
        } else {
          showErrorSnackbar(
              context, 'Terjadi kesalahan jaringan: ${e.message}');
        }
      } else {
        showErrorSnackbar(context, 'Terjadi kesalahan: $e');
      }
    } finally {
      if (mounted) {
        ref.read(loadingProvider.notifier).state = false;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(loadingProvider);

    return AuthRecoveryScaffold(
      step: 1,
      icon: Icons.sms_outlined,
      heading: 'Lupa Password',
      subtitle:
          'Masukkan nomor WhatsApp atau telepon yang terdaftar untuk menerima kode OTP verifikasi.',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AuthFieldLabel(label: 'Nomor Telepon / WhatsApp'),
          const SizedBox(height: 8),
          AuthTextField(
            controller: phoneController,
            hintText: 'contoh: 08xxxxxxxxxx',
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.done,
            prefixIcon: Icons.phone_outlined,
            onSubmitted: (_) {
              if (!isLoading) _submitPhone();
            },
          ),
          const SizedBox(height: 28),
          AuthSubmitButton(
            label: 'Kirim Kode OTP',
            loadingLabel: 'Mengirim OTP...',
            isLoading: isLoading,
            onTap: _submitPhone,
          ),
        ],
      ),
    );
  }
}
