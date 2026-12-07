import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iqacs/functions/snackbar_func.dart';
import 'package:iqacs/providers/change_password_provider.dart';
import 'package:iqacs/providers/forgot_password_provider.dart';
import 'package:iqacs/widgets/auth_widgets.dart';
import 'package:iqacs/widgets/iqacs_icons.dart';

class ChangePassword extends ConsumerStatefulWidget {
  const ChangePassword({super.key});

  @override
  ConsumerState<ChangePassword> createState() => ChangePasswordState();
}

class ChangePasswordState extends ConsumerState<ChangePassword> {
  final TextEditingController _oldPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _hideOld = true;
  bool _hideNew = true;
  bool _hideConfirm = true;

  @override
  void dispose() {
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration({
    required String hintText,
    required bool obscured,
    required VoidCallback onToggle,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: GoogleFonts.poppins(
        color: AuthPalette.inkMuted.withValues(alpha: 0.65),
        fontSize: 14,
      ),
      filled: true,
      fillColor: AuthPalette.canvas,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      suffixIcon: TextButton(
        onPressed: onToggle,
        child: Text(
          obscured ? 'Tampilkan' : 'Tutup',
          style: GoogleFonts.poppins(
            color: AuthPalette.forest,
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AuthPalette.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF42A510), width: 1.6),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AuthPalette.canvas,
      appBar: AppBar(
        backgroundColor: AuthPalette.canvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leadingWidth: 64,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16, top: 8, bottom: 8),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => Navigator.pop(context),
            child: Container(
              decoration: BoxDecoration(
                color: AuthPalette.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AuthPalette.border),
              ),
              child: const Center(
                child: IqacsIcon(
                  IqacsIconType.arrowLeft,
                  size: 18,
                  color: AuthPalette.ink,
                ),
              ),
            ),
          ),
        ),
        title: Text(
          'Ubah Kata Sandi',
          style: GoogleFonts.poppins(
            color: AuthPalette.ink,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF0D1D12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFF1F3626)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A2B1F),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: const Center(
                        child: IqacsIcon(
                          IqacsIconType.lock,
                          size: 22,
                          color: Color(0xFFBFFA01),
                        ),
                      ),
                    ),
                    const Gap(14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Keamanan Akun Operator',
                            style: GoogleFonts.poppins(
                              color: const Color(0xFFFAFBF9),
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'Gunakan kombinasi kata sandi yang kuat dan mudah Anda ingat.',
                            style: GoogleFonts.poppins(
                              color: const Color(0xFFD0DDD3),
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Gap(18),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AuthPalette.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AuthPalette.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AuthFieldLabel(label: 'Kata Sandi Lama'),
                    const Gap(6),
                    TextField(
                      controller: _oldPasswordController,
                      obscureText: _hideOld,
                      style: GoogleFonts.poppins(
                          color: AuthPalette.ink, fontSize: 15),
                      decoration: _inputDecoration(
                        hintText: 'Masukkan kata sandi lama',
                        obscured: _hideOld,
                        onToggle: () => setState(() => _hideOld = !_hideOld),
                      ),
                    ),
                    const Gap(16),
                    const AuthFieldLabel(label: 'Kata Sandi Baru'),
                    const Gap(6),
                    TextField(
                      controller: _newPasswordController,
                      obscureText: _hideNew,
                      style: GoogleFonts.poppins(
                          color: AuthPalette.ink, fontSize: 15),
                      decoration: _inputDecoration(
                        hintText: 'Minimal 6 karakter',
                        obscured: _hideNew,
                        onToggle: () => setState(() => _hideNew = !_hideNew),
                      ),
                    ),
                    const Gap(16),
                    const AuthFieldLabel(label: 'Konfirmasi Kata Sandi Baru'),
                    const Gap(6),
                    TextField(
                      controller: _confirmPasswordController,
                      obscureText: _hideConfirm,
                      style: GoogleFonts.poppins(
                          color: AuthPalette.ink, fontSize: 15),
                      decoration: _inputDecoration(
                        hintText: 'Ulangi kata sandi baru',
                        obscured: _hideConfirm,
                        onToggle: () =>
                            setState(() => _hideConfirm = !_hideConfirm),
                      ),
                    ),
                    const Gap(22),
                    SizedBox(
                      width: double.infinity,
                      child: Consumer(builder: (context, ref, _) {
                        final isLoading = ref.watch(loadingProvider);
                        return ElevatedButton(
                          onPressed: isLoading
                              ? null
                              : () async {
                                  final oldPassword =
                                      _oldPasswordController.text;
                                  final newPassword =
                                      _newPasswordController.text;
                                  final confirmPassword =
                                      _confirmPasswordController.text;

                                  if (oldPassword.isEmpty ||
                                      newPassword.isEmpty ||
                                      confirmPassword.isEmpty) {
                                    showErrorSnackbar(context,
                                        'Semua kolom kata sandi wajib diisi.');
                                    return;
                                  }

                                  ref.read(loadingProvider.notifier).state =
                                      true;
                                  try {
                                    final params = ChangePasswordParams(
                                      oldPassword: oldPassword,
                                      newPassword: newPassword,
                                      confirmPassword: confirmPassword,
                                    );
                                    final responseServer = await ref.read(
                                        changePasswordProvider(params).future);
                                    if (!context.mounted) return;
                                    if (responseServer.status == 'success') {
                                      showSuccessSnackbar(
                                          context, responseServer.message);
                                      Future.delayed(
                                          const Duration(seconds: 2), () {
                                        if (context.mounted) {
                                          Navigator.pop(context);
                                        }
                                      });
                                    } else {
                                      showErrorSnackbar(
                                          context, responseServer.message);
                                    }
                                  } catch (e) {
                                    if (context.mounted) {
                                      showErrorSnackbar(context,
                                          'Terjadi kesalahan: ${e.toString()}');
                                    }
                                  } finally {
                                    ref.read(loadingProvider.notifier).state =
                                        false;
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AuthPalette.forest,
                            foregroundColor: Colors.white,
                            minimumSize: const Size.fromHeight(50),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: isLoading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(
                                  'Simpan Kata Sandi',
                                  style: GoogleFonts.poppins(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
