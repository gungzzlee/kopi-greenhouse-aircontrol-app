import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iqacs/constants/api_constant.dart';
import 'package:iqacs/models/model_data_predict.dart';

import 'package:iqacs/providers/diagnosa_provider.dart';
import 'package:iqacs/providers/forgot_password_provider.dart';
import 'package:iqacs/widgets/gemini_markdown_view.dart';
import 'package:shimmer/shimmer.dart';

class DetailAnalyticScreen extends ConsumerStatefulWidget {
  final String id;
  const DetailAnalyticScreen({super.key, required this.id});

  @override
  ConsumerState<DetailAnalyticScreen> createState() =>
      _DetailAnalyticScreenState();
}

class _DetailAnalyticScreenState extends ConsumerState<DetailAnalyticScreen> {
  final ScrollController _scrollController = ScrollController();
  @override
  Widget build(BuildContext context) {
    final getResultDiagnosaHandle = ref.watch(getDetailDataDiagnosa(widget.id));
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(14.0),
          child: SingleChildScrollView(
            controller: _scrollController,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    getResultDiagnosaHandle.when(
                      data: (data) {
                        if (data is SuccessResponsePredict) {
                          logger.d(data.data.file);
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: Image(
                              image: NetworkImage(
                                  "${ApiConstants.fotoDiagnosaPath}${data.data.file}"),
                              width: MediaQuery.of(context).size.width,
                              fit: BoxFit.cover,
                            ),
                          );
                        } else if (data is ErrorResponsePredict) {
                          return Image(
                            image: const AssetImage(
                                "assets/images/masonry/masonry (1).jpg"),
                            width: MediaQuery.of(context).size.width,
                            fit: BoxFit.cover,
                          );
                        } else {
                          return const Text('Unknown data type');
                        }
                      },
                      error: (error, stackTrace) => Text(error.toString()),
                      loading: () => Shimmer.fromColors(
                        baseColor: Colors.grey[300]!,
                        highlightColor: Colors.grey[100]!,
                        child: Container(
                          width: MediaQuery.of(context).size.width,
                          height: 350,
                          color: Colors.grey[300],
                        ),
                      ),
                    ),
                    Positioned(
                      top: 20,
                      left: 20,
                      child: Center(
                        child: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: BackdropFilter(
                              filter:
                                  ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(0.0),
                                  child: Row(
                                    children: [
                                      IconButton(
                                        icon: const Icon(
                                            Icons.arrow_back_ios_rounded,
                                            color:
                                                Colors.white), // Ikon kembali
                                        onPressed: () {
                                          // Tindakan saat ikon ditekan
                                          Navigator.pop(context);
                                        },
                                      ),
                                      const Spacer(), // Menjaga jarak antara ikon dan batas kanan
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                DiagnosaResultHeader(diagnosaAsync: getResultDiagnosaHandle),
                const SizedBox(height: 12),
                getResultDiagnosaHandle.when(
                  data: (data) {
                    if (data is SuccessResponsePredict) {
                      return GeminiMarkdownView(
                        markdown: data.data.deskripsi ?? '',
                      );
                    } else if (data is ErrorResponsePredict) {
                      return const Text('Gagal memuat deskripsi diagnosa.');
                    } else {
                      return const Text('Data diagnosa tidak dikenali.');
                    }
                  },
                  error: (error, stackTrace) => Center(
                    child: Text(
                      'Terjadi kesalahan: $error',
                      style: GoogleFonts.poppins(
                        color: Colors.red,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  loading: () => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Shimmer.fromColors(
                        baseColor: Colors.grey[300]!,
                        highlightColor: Colors.grey[100]!,
                        child: Container(
                          width: 150,
                          height: 20,
                          decoration: BoxDecoration(
                              borderRadius:
                                  const BorderRadius.all(Radius.circular(100)),
                              color: Colors.grey[300]),
                        ),
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      Shimmer.fromColors(
                        baseColor: Colors.grey[300]!,
                        highlightColor: Colors.grey[100]!,
                        child: Container(
                          width: 250,
                          height: 20,
                          decoration: BoxDecoration(
                              borderRadius:
                                  const BorderRadius.all(Radius.circular(100)),
                              color: Colors.grey[300]),
                        ),
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      Shimmer.fromColors(
                        baseColor: Colors.grey[300]!,
                        highlightColor: Colors.grey[100]!,
                        child: Container(
                          width: 80,
                          height: 20,
                          decoration: BoxDecoration(
                              borderRadius:
                                  const BorderRadius.all(Radius.circular(100)),
                              color: Colors.grey[300]),
                        ),
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    // Jangan lupa dispose ScrollController
    _scrollController.dispose();
    super.dispose();
  }
}
