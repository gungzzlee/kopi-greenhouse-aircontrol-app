import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iqacs/functions/diagnosa_label.dart';
import 'package:iqacs/models/model_data_predict.dart';
import 'package:shimmer/shimmer.dart';

/// Responsive header row showing the diagnosis title + accuracy badge without horizontal overflow.
class DiagnosaResultHeader extends StatelessWidget {
  final AsyncValue<dynamic> diagnosaAsync;

  const DiagnosaResultHeader({super.key, required this.diagnosaAsync});

  @override
  Widget build(BuildContext context) {
    return diagnosaAsync.when(
      data: (data) {
        if (data is SuccessResponsePredict) {
          final label = diagnosaLabel(data.data.diagnosa);
          final akurasiDouble =
              double.tryParse(data.data.keakuratan.replaceAll('%', '')) ?? 0.0;
          final akurasiFormatted = '${akurasiDouble.toStringAsFixed(2)}%';

          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  '(${data.data.id}) $label',
                  softWrap: true,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    color: const Color(0xFF171717),
                    fontSize: 22,
                    height: 1.2,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 165),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFBFFA01),
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'Akurasi: $akurasiFormatted',
                      maxLines: 1,
                      style: GoogleFonts.poppins(
                        color: const Color(0xFF171717),
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        }
        return Text(
          'Data diagnosa tidak tersedia',
          style: GoogleFonts.poppins(color: const Color(0xFF526456)),
        );
      },
      error: (error, _) => Text(
        error.toString(),
        softWrap: true,
        style: GoogleFonts.poppins(color: Colors.red, fontSize: 13),
      ),
      loading: () => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: Container(
              width: 140,
              height: 24,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(100),
                color: Colors.grey[300],
              ),
            ),
          ),
          Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: Container(
              width: 96,
              height: 30,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(100),
                color: Colors.grey[300],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Renders Gemini Markdown output cleanly (bold, bold-italic `***...***`,
/// headings, bullet lists, numbered lists) without truncating text.
class GeminiMarkdownView extends StatelessWidget {
  final String markdown;

  const GeminiMarkdownView({
    super.key,
    required this.markdown,
  });

  static String normalizeMarkdown(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return 'Deskripsi tidak tersedia.';
    }

    // Ensure headings and lists have clean spacing so CommonMark parses them consistently.
    return trimmed
        .replaceAll('\r\n', '\n')
        .replaceAllMapped(RegExp(r'([^\n])\n(#{1,4}\s)'), (m) => '${m[1]}\n\n${m[2]}')
        .replaceAllMapped(RegExp(r'^(#{1,4})([^\s#])', multiLine: true), (m) => '${m[1]} ${m[2]}');
  }

  @override
  Widget build(BuildContext context) {
    final normalized = normalizeMarkdown(markdown);
    final baseStyle = GoogleFonts.poppins(
      color: const Color(0xFF132016),
      fontSize: 14,
      height: 1.65,
      fontWeight: FontWeight.w400,
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFBF9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD5E1D8)),
      ),
      child: MarkdownBody(
        data: normalized,
        selectable: true,
        softLineBreak: true,
        styleSheet: MarkdownStyleSheet(
          p: baseStyle,
          h1: baseStyle.copyWith(fontSize: 18, fontWeight: FontWeight.w700, height: 1.35),
          h2: baseStyle.copyWith(fontSize: 16.5, fontWeight: FontWeight.w700, height: 1.35),
          h3: baseStyle.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF1B6B3A),
            height: 1.35,
          ),
          h4: baseStyle.copyWith(
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1B6B3A),
          ),
          strong: baseStyle.copyWith(fontWeight: FontWeight.w700, color: const Color(0xFF132016)),
          em: baseStyle.copyWith(fontStyle: FontStyle.italic),
          listBullet: baseStyle.copyWith(
            color: const Color(0xFF1B6B3A),
            fontWeight: FontWeight.w700,
          ),
          blockSpacing: 10,
          listIndent: 20,
          blockquotePadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          blockquoteDecoration: const BoxDecoration(
            color: Color(0xFFEAF2EC),
            border: Border(
              left: BorderSide(color: Color(0xFF1B6B3A), width: 3),
            ),
            borderRadius: BorderRadius.only(
              topRight: Radius.circular(8),
              bottomRight: Radius.circular(8),
            ),
          ),
          code: TextStyle(
            fontFamily: 'monospace',
            fontSize: 13,
            color: const Color(0xFF0D1D12),
            backgroundColor: const Color(0xFFEAF2EC),
          ),
        ),
      ),
    );
  }
}
