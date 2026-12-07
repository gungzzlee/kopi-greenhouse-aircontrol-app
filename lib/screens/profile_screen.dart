import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iqacs/constants/api_constant.dart';
import 'package:iqacs/providers/login_provider.dart';
import 'package:iqacs/providers/user_provider.dart';
import 'package:iqacs/screens/change_password.dart';
import 'package:iqacs/screens/edit_profile_screen.dart';
import 'package:iqacs/screens/login_screen.dart';
import 'package:iqacs/widgets/auth_widgets.dart';
import 'package:iqacs/widgets/iqacs_icons.dart';
import 'package:shimmer/shimmer.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  String _initialsOf(String? name) {
    final parts = (name ?? '')
        .trim()
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .take(2)
        .map((e) => e[0].toUpperCase())
        .join();
    return parts.isEmpty ? 'OP' : parts;
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: const Color(0xFF0D1D12).withValues(alpha: 0.45),
      builder: (ctx) => Dialog(
        backgroundColor: AuthPalette.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AuthPalette.border),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Center(
                  child: IqacsIcon(
                    IqacsIconType.logout,
                    size: 22,
                    color: Color(0xFFB91C1C),
                  ),
                ),
              ),
              const Gap(16),
              Text(
                'Keluar dari akun?',
                style: GoogleFonts.poppins(
                  color: AuthPalette.ink,
                  fontSize: 19,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Gap(6),
              Text(
                'Sesi operator Anda akan diakhiri dan Anda perlu masuk ulang untuk mengakses pemantauan dan pompa.',
                style: GoogleFonts.poppins(
                  color: AuthPalette.inkMuted,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
              const Gap(22),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.of(ctx).pop(false),
                      style: TextButton.styleFrom(
                        backgroundColor: AuthPalette.wash,
                        foregroundColor: AuthPalette.ink,
                        minimumSize: const Size(0, 44),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: const BorderSide(color: AuthPalette.border),
                        ),
                      ),
                      child: Text(
                        'Batal',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  const Gap(10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(ctx).pop(true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFB91C1C),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        minimumSize: const Size(0, 44),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Keluar',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (confirmed == true && context.mounted) {
      await ref.read(loginProvider.notifier).logout();
      if (context.mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (context) => const LoginScreen(title: 'Login'),
          ),
          (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final penggunaResponse = ref.watch(getDataPenggunaProvider);

    return Scaffold(
      backgroundColor: AuthPalette.canvas,
      body: SafeArea(
        child: RefreshIndicator(
          color: AuthPalette.forest,
          onRefresh: () async => ref.invalidate(getDataPenggunaProvider),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const IqacsBrandMark(size: 34),
                    const Gap(12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Profil Operator',
                          style: GoogleFonts.poppins(
                            color: AuthPalette.ink,
                            fontSize: 21,
                            fontWeight: FontWeight.w600,
                            height: 1.2,
                          ),
                        ),
                        Text(
                          'Pengaturan akun & keamanan IQACS',
                          style: GoogleFonts.poppins(
                            color: AuthPalette.inkMuted,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const Gap(20),

                // Deep Forest Hero Account Card (matches Web /profile card)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0D1D12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFF1F3626)),
                  ),
                  child: penggunaResponse.when(
                    data: (res) {
                      final nama = res.pengguna?.nama ?? 'Operator';
                      final role = (res.user?.role ?? 'operator').trim();
                      final roleLabel = role.isEmpty
                          ? 'Operator'
                          : role[0].toUpperCase() +
                              role.substring(1).toLowerCase();
                      final foto = res.pengguna?.foto;
                      final hasPhoto = foto != null &&
                          foto.trim().isNotEmpty &&
                          foto != 'avatar.png';
                      final phone = res.user?.noTelepon ?? '-';
                      final bio = (res.pengguna?.deskripsi ?? '').trim();
                      final alamat = (res.pengguna?.alamat ?? '').trim();

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(2.5),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: const Color(0xFFBFFA01),
                                    width: 2,
                                  ),
                                ),
                                child: ClipOval(
                                  child: hasPhoto
                                      ? Image.network(
                                          '${ApiConstants.baseUrl}${ApiConstants.fotoProfilPath}$foto',
                                          width: 66,
                                          height: 66,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) =>
                                              _InitialAvatar(
                                                  initials: _initialsOf(nama)),
                                        )
                                      : _InitialAvatar(
                                          initials: _initialsOf(nama)),
                                ),
                              ),
                              const Gap(14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      nama,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.poppins(
                                        color: const Color(0xFFFAFBF9),
                                        fontSize: 19,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const Gap(6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF1A2B1F),
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                      child: Text(
                                        roleLabel,
                                        style: GoogleFonts.poppins(
                                          color: const Color(0xFFBFFA01),
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if (bio.isNotEmpty) ...[
                            const Gap(14),
                            Text(
                              bio,
                              style: GoogleFonts.poppins(
                                color: const Color(0xFFD0DDD3),
                                fontSize: 13.5,
                                height: 1.5,
                              ),
                            ),
                          ],
                          const Gap(14),
                          Container(
                            padding: const EdgeInsets.only(top: 12),
                            decoration: const BoxDecoration(
                              border: Border(
                                top: BorderSide(color: Color(0xFF233B2A)),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _InfoRow(label: 'Nomor HP', value: phone),
                                if (alamat.isNotEmpty) ...[
                                  const Gap(4),
                                  _InfoRow(label: 'Alamat', value: alamat),
                                ],
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                    loading: () => Shimmer.fromColors(
                      baseColor: const Color(0xFF1A2B1F),
                      highlightColor: const Color(0xFF26402D),
                      child: Row(
                        children: [
                          Container(
                            width: 68,
                            height: 68,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const Gap(14),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 150,
                                height: 18,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              const Gap(8),
                              Container(
                                width: 80,
                                height: 14,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    error: (err, _) => Text(
                      'Gagal memuat profil akun. Tarik ke bawah untuk memuat ulang.',
                      style: GoogleFonts.poppins(
                        color: const Color(0xFFD0DDD3),
                        fontSize: 13.5,
                      ),
                    ),
                  ),
                ),

                const Gap(18),
                Text(
                  'PENGATURAN AKUN',
                  style: GoogleFonts.poppins(
                    color: AuthPalette.inkMuted,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.7,
                  ),
                ),
                const Gap(10),

                Container(
                  decoration: BoxDecoration(
                    color: AuthPalette.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AuthPalette.border),
                  ),
                  child: Column(
                    children: [
                      _ProfileMenuTile(
                        icon: IqacsIconType.user,
                        title: 'Data Pribadi & Foto',
                        subtitle: 'Ubah nama, nomor HP, alamat, dan bio',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const EditProfileScreen(),
                          ),
                        ),
                      ),
                      const Divider(
                        height: 1,
                        thickness: 1,
                        color: AuthPalette.border,
                        indent: 16,
                        endIndent: 16,
                      ),
                      _ProfileMenuTile(
                        icon: IqacsIconType.lock,
                        title: 'Ubah Kata Sandi',
                        subtitle: 'Perbarui kata sandi masuk dasbor',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const ChangePassword(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const Gap(16),
                InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => _confirmLogout(context, ref),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 15),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF2F2),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFFECACA)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(11),
                            border: Border.all(color: const Color(0xFFFECACA)),
                          ),
                          child: const Center(
                            child: IqacsIcon(
                              IqacsIconType.logout,
                              size: 20,
                              color: Color(0xFFB91C1C),
                            ),
                          ),
                        ),
                        const Gap(14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Keluar dari Akun',
                                style: GoogleFonts.poppins(
                                  color: const Color(0xFF991B1B),
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                'Akhiri sesi login perangkat ini',
                                style: GoogleFonts.poppins(
                                  color: const Color(0xFFB91C1C),
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const IqacsIcon(
                          IqacsIconType.chevronRight,
                          size: 18,
                          color: Color(0xFFB91C1C),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InitialAvatar extends StatelessWidget {
  final String initials;

  const _InitialAvatar({required this.initials});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 66,
      height: 66,
      color: const Color(0xFF1A2B1F),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: GoogleFonts.poppins(
          color: const Color(0xFFBFFA01),
          fontSize: 22,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 78,
          child: Text(
            label,
            style: GoogleFonts.poppins(
              color: const Color(0xFF9FB1A3),
              fontSize: 12.5,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: GoogleFonts.poppins(
              color: const Color(0xFFFAFBF9),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _ProfileMenuTile extends StatelessWidget {
  final IqacsIconType icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ProfileMenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AuthPalette.wash,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AuthPalette.border),
              ),
              child: Center(
                child: IqacsIcon(
                  icon,
                  size: 20,
                  color: AuthPalette.forest,
                ),
              ),
            ),
            const Gap(14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      color: AuthPalette.ink,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      color: AuthPalette.inkMuted,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),
            const IqacsIcon(
              IqacsIconType.chevronRight,
              size: 18,
              color: AuthPalette.inkMuted,
            ),
          ],
        ),
      ),
    );
  }
}
