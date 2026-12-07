import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// Shared daylight botanical tokens for auth & recovery screens.
abstract final class AuthPalette {
  static const canvas = Color(0xFFFAFBF9);
  static const surface = Colors.white;
  static const wash = Color(0xFFEAF2EC);
  static const border = Color(0xFFD5E1D8);
  static const forest = Color(0xFF1B6B3A);
  static const forestPressed = Color(0xFF14532D);
  static const ink = Color(0xFF132016);
  static const inkMuted = Color(0xFF526456);
}

class AuthFieldLabel extends StatelessWidget {
  final String label;

  const AuthFieldLabel({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: GoogleFonts.poppins(
        color: AuthPalette.ink,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class AuthTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final bool obscureText;
  final IconData prefixIcon;
  final IconData? suffixIcon;
  final String? suffixLabel;
  final VoidCallback? onSuffixTap;
  final ValueChanged<String>? onSubmitted;

  const AuthTextField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.keyboardType,
    required this.textInputAction,
    required this.prefixIcon,
    this.obscureText = false,
    this.suffixIcon,
    this.suffixLabel,
    this.onSuffixTap,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      obscureText: obscureText,
      cursorColor: AuthPalette.forest,
      onSubmitted: onSubmitted,
      style: GoogleFonts.poppins(
        color: AuthPalette.ink,
        fontSize: 14.5,
        fontWeight: FontWeight.w400,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: GoogleFonts.poppins(
          color: AuthPalette.inkMuted.withValues(alpha: 0.65),
          fontSize: 14,
        ),
        filled: true,
        fillColor: AuthPalette.surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        prefixIcon: Icon(prefixIcon, color: AuthPalette.inkMuted, size: 20),
        suffixIcon: suffixIcon != null
            ? IconButton(
                tooltip: suffixLabel,
                icon: Icon(suffixIcon, color: AuthPalette.inkMuted, size: 20),
                onPressed: onSuffixTap,
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              )
            : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AuthPalette.border, width: 1.2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AuthPalette.border, width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AuthPalette.forest, width: 1.8),
        ),
      ),
    );
  }
}

class AuthSubmitButton extends StatefulWidget {
  final String label;
  final String loadingLabel;
  final bool isLoading;
  final VoidCallback onTap;

  const AuthSubmitButton({
    super.key,
    required this.label,
    this.loadingLabel = 'Memproses...',
    required this.isLoading,
    required this.onTap,
  });

  @override
  State<AuthSubmitButton> createState() => _AuthSubmitButtonState();
}

class _AuthSubmitButtonState extends State<AuthSubmitButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _pressed && !widget.isLoading ? 0.985 : 1.0,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOutCubic,
      child: Material(
        color: widget.isLoading
            ? AuthPalette.forest.withValues(alpha: 0.85)
            : _pressed
                ? AuthPalette.forestPressed
                : AuthPalette.forest,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: widget.isLoading ? null : widget.onTap,
          onHighlightChanged: (v) => setState(() => _pressed = v),
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(
            width: double.infinity,
            height: 54,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                child: widget.isLoading
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(
                            width: 19,
                            height: 19,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.3,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Flexible(
                            child: Text(
                              widget.loadingLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              widget.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shared 3-step recovery layout for Forgot Password -> OTP -> Reset Password.
class AuthRecoveryScaffold extends StatelessWidget {
  final int step;
  final int totalSteps;
  final IconData icon;
  final String heading;
  final String subtitle;
  final Widget body;

  const AuthRecoveryScaffold({
    super.key,
    required this.step,
    this.totalSteps = 3,
    required this.icon,
    required this.heading,
    required this.subtitle,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isCompact = size.height < 680;
    final horizontalPad = math.min(math.max(size.width * 0.07, 24.0), 40.0);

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
              child: Column(
                children: [
                  // Top bar with Back button and 3-step recovery progress
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      horizontalPad - 10,
                      isCompact ? 6 : 12,
                      horizontalPad,
                      4,
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: 'Kembali',
                          onPressed: () => Navigator.maybePop(context),
                          icon: const Icon(
                            Icons.arrow_back_rounded,
                            color: AuthPalette.ink,
                            size: 22,
                          ),
                          constraints:
                              const BoxConstraints(minWidth: 48, minHeight: 48),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Row(
                            children: List.generate(totalSteps, (i) {
                              final filled = i < step;
                              return Expanded(
                                child: Container(
                                  height: 4,
                                  margin: EdgeInsets.only(
                                      right: i < totalSteps - 1 ? 6 : 0),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(99),
                                    color: filled
                                        ? AuthPalette.forest
                                        : AuthPalette.border,
                                  ),
                                ),
                              );
                            }),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '$step/$totalSteps',
                          style: GoogleFonts.poppins(
                            color: AuthPalette.inkMuted,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Scrollable body
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(
                        horizontalPad,
                        isCompact ? 14 : 24,
                        horizontalPad,
                        28,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: AuthPalette.wash,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              icon,
                              color: AuthPalette.forest,
                              size: 23,
                            ),
                          ),
                          SizedBox(height: isCompact ? 18 : 22),
                          Text(
                            heading,
                            style: GoogleFonts.bricolageGrotesque(
                              color: AuthPalette.ink,
                              fontSize: math.min(
                                  math.max(size.width * 0.078, 27.0), 33.0),
                              fontWeight: FontWeight.w700,
                              height: 1.12,
                              letterSpacing: -0.7,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            subtitle,
                            style: GoogleFonts.poppins(
                              color: AuthPalette.inkMuted,
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              height: 1.55,
                            ),
                          ),
                          SizedBox(height: isCompact ? 24 : 32),
                          body,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
