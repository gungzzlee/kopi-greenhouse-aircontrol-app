import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:iqacs/constants/api_constant.dart';
import 'package:iqacs/providers/user_provider.dart';
import 'package:iqacs/widgets/auth_widgets.dart';
import 'package:iqacs/widgets/iqacs_icons.dart';
import 'package:shimmer/shimmer.dart';

class CustomAppbar extends ConsumerWidget {
  const CustomAppbar({super.key});

  String _formatDate(DateTime now) {
    try {
      return DateFormat('EEEE, d MMMM y', 'id_ID').format(now);
    } catch (_) {
      return DateFormat('EEEE, d MMMM y').format(now);
    }
  }

  String _firstNameOf(String? fullName) {
    final trimmed = fullName?.trim() ?? '';
    if (trimmed.isEmpty) return 'User!';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  Widget _defaultAvatar() {
    return Image.asset(
      'assets/images/agung.jpg',
      width: 50,
      height: 50,
      fit: BoxFit.cover,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final res = ref.watch(getDataPenggunaProvider);
    final formattedDate = _formatDate(DateTime.now());

    return Row(
      children: [
        ClipOval(
          child: Container(
            padding: const EdgeInsets.all(2.0),
            decoration: const BoxDecoration(
              color: AuthPalette.forest,
            ),
            child: ClipOval(
              child: Container(
                padding: const EdgeInsets.all(2.0),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.all(Radius.circular(10.0)),
                ),
                child: ClipOval(
                  child: res.when(
                    data: (fotoUrl) {
                      final foto = fotoUrl.pengguna?.foto;
                      return (foto != null && foto.trim().isNotEmpty)
                          ? Image.network(
                              '${ApiConstants.baseUrl}${ApiConstants.fotoProfilPath}$foto',
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => _defaultAvatar(),
                            )
                          : _defaultAvatar();
                    },
                    loading: () => Shimmer.fromColors(
                      baseColor: Colors.grey.shade300,
                      highlightColor: Colors.grey.shade100,
                      child: Container(
                        width: 50,
                        height: 50,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    error: (err, stack) => _defaultAvatar(),
                  ),
                ),
              ),
            ),
          ),
        ),
        const Gap(10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              res.when(
                data: (data) => Text(
                  'Pagi, ${_firstNameOf(data.pengguna?.nama)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    color: const Color(0xFF171717),
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                loading: () => Shimmer.fromColors(
                  baseColor: Colors.grey[300]!,
                  highlightColor: Colors.grey[100]!,
                  child: FractionallySizedBox(
                    widthFactor: 0.55,
                    alignment: Alignment.centerLeft,
                    child: Container(
                      height: 20,
                      decoration: BoxDecoration(
                        borderRadius:
                            const BorderRadius.all(Radius.circular(100)),
                        color: Colors.grey[300],
                      ),
                    ),
                  ),
                ),
                error: (error, _) => Text(
                  'Pagi, User!',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    color: const Color(0xFF171717),
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                formattedDate,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  color: const Color(0xFF171717),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        const Gap(10),
        InkWell(
          customBorder: const CircleBorder(),
          onTap: () {},
          child: Stack(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AuthPalette.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AuthPalette.border),
                ),
                child: const Center(
                  child: IqacsIcon(
                    IqacsIconType.bell,
                    size: 20,
                    color: AuthPalette.ink,
                  ),
                ),
              ),
              Positioned(
                top: 9,
                right: 9,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: const Color(0xFF42A510),
                    shape: BoxShape.circle,
                    border: Border.all(color: AuthPalette.surface, width: 1.5),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
