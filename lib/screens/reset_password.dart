import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iqacs/functions/snackbar_func.dart';
import 'package:iqacs/providers/check_otp_provider.dart';
import 'package:iqacs/providers/forgot_password_provider.dart';
import 'package:iqacs/screens/login_screen.dart';
import 'package:iqacs/widgets/auth_widgets.dart';

class ResetPassword extends ConsumerStatefulWidget {
  final String noTelfon;

  const ResetPassword({super.key, required this.noTelfon});

  @override
  ResetPasswordState createState() => ResetPasswordState();
}

class ResetPasswordState extends ConsumerState<ResetPassword> {
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submitReset() async {
    FocusScope.of(context).unfocus();
    final password = _newPasswordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (password.isEmpty || confirmPassword.isEmpty) {
      showErrorSnackbar(
          context, 'Password baru dan konfirmasi tidak boleh kosong.');
      return;
    }

    if (password != confirmPassword) {
      showErrorSnackbar(context, 'Konfirmasi password tidak cocok!');
      return;
    }

    ref.read(loadingProvider.notifier).state = true;

    try {
      final params = ParamsResetPassword(
        noTelfon: widget.noTelfon,
        password: password,
        confirmPassword: confirmPassword,
      );
      logger.d('Memulai reset password dengan params: $params');
      ref.invalidate(resetPasswordProvider(params));
      final responseServer =
          await ref.read(resetPasswordProvider(params).future);
      logger.d(
          'Respons dari server: ${responseServer.message}, Status: ${responseServer.status}');

      if (!mounted) return;
      if (responseServer.status == 'success') {
        showSuccessSnackbar(context, responseServer.message);
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (_) => const LoginScreen(title: 'Login | IQACS'),
              ),
              (route) => false,
            );
          }
        });
      } else {
        showErrorSnackbar(context, responseServer.message);
      }
    } catch (e, stackTrace) {
      logger.d('Terjadi kesalahan selama reset password: $e');
      logger.d('Stack trace: $stackTrace');
      if (mounted) {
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
      step: 3,
      icon: Icons.lock_reset_rounded,
      heading: 'Buat Password Baru',
      subtitle:
          'Atur password baru untuk akun ${widget.noTelfon} agar dapat masuk kembali.',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AuthFieldLabel(label: 'Password Baru'),
          const SizedBox(height: 8),
          AuthTextField(
            controller: _newPasswordController,
            hintText: 'Masukkan password baru',
            keyboardType: TextInputType.visiblePassword,
            textInputAction: TextInputAction.next,
            obscureText: _obscureNew,
            prefixIcon: Icons.lock_outline_rounded,
            suffixIcon: _obscureNew
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            suffixLabel:
                _obscureNew ? 'Tampilkan password' : 'Sembunyikan password',
            onSuffixTap: () => setState(() => _obscureNew = !_obscureNew),
          ),
          const SizedBox(height: 18),
          const AuthFieldLabel(label: 'Konfirmasi Password'),
          const SizedBox(height: 8),
          AuthTextField(
            controller: _confirmPasswordController,
            hintText: 'Ulangi password baru',
            keyboardType: TextInputType.visiblePassword,
            textInputAction: TextInputAction.done,
            obscureText: _obscureConfirm,
            prefixIcon: Icons.lock_outline_rounded,
            suffixIcon: _obscureConfirm
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            suffixLabel:
                _obscureConfirm ? 'Tampilkan password' : 'Sembunyikan password',
            onSuffixTap: () =>
                setState(() => _obscureConfirm = !_obscureConfirm),
            onSubmitted: (_) {
              if (!isLoading) _submitReset();
            },
          ),
          const SizedBox(height: 28),
          AuthSubmitButton(
            label: 'Simpan Perubahan',
            loadingLabel: 'Menyimpan...',
            isLoading: isLoading,
            onTap: _submitReset,
          ),
        ],
      ),
    );
  }
}
