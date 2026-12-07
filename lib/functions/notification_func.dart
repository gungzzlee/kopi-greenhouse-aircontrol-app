import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iqacs/widgets/iqacs_icons.dart';

void showNotificationSpraying(BuildContext context, bool isSwitchOn) {
  OverlayEntry overlayEntry;
  overlayEntry = OverlayEntry(
    builder: (context) => Positioned(
      top: 50,
      left: 20,
      right: 20,
      child: Material(
        color: Colors.transparent,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 1.0),
          duration: const Duration(milliseconds: 300),
          builder: (context, value, child) {
            return Opacity(
              opacity: value,
              child: Transform.translate(
                offset: Offset(0, (1 - value) * -50),
                child: child,
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF0D1D12),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSwitchOn
                    ? const Color(0xFF223828)
                    : const Color(0xFF7F1D1D),
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0D1D12).withValues(alpha: 0.25),
                  spreadRadius: 1,
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Center(
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: isSwitchOn
                          ? const Color(0xFFBFFA01).withValues(alpha: 0.16)
                          : const Color(0xFFF87171).withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: IqacsIcon(
                        IqacsIconType.pump,
                        size: 22,
                        color: isSwitchOn
                            ? const Color(0xFFBFFA01)
                            : const Color(0xFFFCA5A5),
                      ),
                    ),
                  ),
                  const Gap(10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Penyemprotan ${isSwitchOn ? 'Diaktifkan' : 'Dimatikan'}!",
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                          overflow: TextOverflow.ellipsis,
                          softWrap: true,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Penyemprotan ${isSwitchOn ? 'diaktifkan' : 'dimatikan'}, untuk ${isSwitchOn ? 'menonaktifkan' : 'mengaktifkan'} silahkan tekan ulang tombol!",
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                          ),
                          overflow: TextOverflow.visible,
                          softWrap: true,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Overlay.of(context).insert(overlayEntry);

  Future.delayed(const Duration(milliseconds: 1700), () {
    if (overlayEntry.mounted) {
      overlayEntry.markNeedsBuild();
    }
  });

  Future.delayed(const Duration(seconds: 2), () {
    if (overlayEntry.mounted) {
      overlayEntry.remove();
    }
  });
}
