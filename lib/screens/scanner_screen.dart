import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gap/gap.dart';
import 'package:image_picker/image_picker.dart';
import 'package:iqacs/constants/api_constant.dart';
import 'package:iqacs/functions/diagnosa_label.dart';
import 'package:iqacs/functions/snackbar_func.dart';
import 'package:iqacs/models/model_data_predict.dart';
import 'package:iqacs/providers/diagnosa_provider.dart';
import 'package:iqacs/providers/forgot_password_provider.dart';
import 'package:iqacs/screens/analytic_screen.dart';
import 'package:iqacs/screens/detail_analytic_screen.dart';
import 'package:iqacs/screens/predict_result_screen.dart';
import 'package:iqacs/widgets/iqacs_icons.dart';
import 'package:shimmer/shimmer.dart';
import 'package:timeago/timeago.dart' as timeago;

class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({super.key});

  @override
  ScannerScreenState createState() => ScannerScreenState();
}

class ScannerScreenState extends ConsumerState<ScannerScreen> {
  @override
  void initState() {
    super.initState();
    timeago.setLocaleMessages('id', timeago.IdMessages());
  }

  String _titleCase(String value) => diagnosaLabel(value);

  // Model hanya membutuhkan 256x256 piksel, jadi foto diperkecil sebelum diunggah
  // agar upload cepat dan tidak melebihi batas ukuran file server.
  static const double _maxUploadDimension = 1280;
  static const int _uploadImageQuality = 90;

  Future<void> openFilePicker(BuildContext context, WidgetRef ref) async {
    final loadingNotifier = ref.read(loadingProvider.notifier);

    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: _maxUploadDimension,
        maxHeight: _maxUploadDimension,
        imageQuality: _uploadImageQuality,
      );

      if (image != null) {
        try {
          loadingNotifier.state = true;

          final diagnosa = await ref.read(predictProvider(image).future);

          final message = diagnosa.success
              ? 'Prediksi berhasil: ${diagnosa.message ?? ''}'
              : 'Gagal: ${diagnosa.message ?? 'Tidak ada pesan error'}';

          logger.d(message);

          if (context.mounted) {
            if (diagnosa.success) {
              showSuccessSnackbar(context, 'Prediksi Berhasil dilakukan');
              if (diagnosa.diagnosis != null) {
                Timer(const Duration(seconds: 2), () {
                  ref.invalidate(getResultDataDiagnosaProvider);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const PredictResultScreen(),
                      maintainState: true,
                      fullscreenDialog: true,
                    ),
                  ).then((_) {
                    ref.read(loadingProvider.notifier).state = false;
                    ref.read(loaderDiagnosa.notifier).state = false;
                  });
                });
              }
            } else {
              showErrorSnackbar(context, message);
            }
          }
        } catch (error) {
          logger.d('Gagal memproses gambar: $error');

          if (context.mounted) {
            showErrorSnackbar(context, 'Gagal memproses gambar: $error');
          }
        } finally {
          // Nonaktifkan loading
          loadingNotifier.state = false;
        }
      } else {
        logger.d('Tidak ada file yang dipilih');

        if (context.mounted) {
          showErrorSnackbar(context, 'Tidak ada file yang dipilih');
        }
      }
    } catch (error) {
      logger.d('Gagal mengunggah gambar: $error');

      if (context.mounted) {
        showErrorSnackbar(context, 'Gagal mengunggah gambar: $error');
      }
    } finally {
      // Pastikan loading dinonaktifkan
      loadingNotifier.state = false;
    }
  }

  Future<void> openCameraPicker(BuildContext context, WidgetRef ref) async {
    final loadingNotifier = ref.read(loaderDiagnosa.notifier);

    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.camera,
        maxWidth: _maxUploadDimension,
        maxHeight: _maxUploadDimension,
        imageQuality: _uploadImageQuality,
      );

      if (image != null) {
        try {
          loadingNotifier.state = true;

          final diagnosa = await ref.read(predictProvider(image).future);

          final message = diagnosa.success
              ? 'Prediksi berhasil: ${diagnosa.message ?? ''}'
              : 'Gagal: ${diagnosa.message ?? 'Tidak ada pesan error'}';

          logger.d(message);

          if (context.mounted) {
            if (diagnosa.success) {
              showSuccessSnackbar(context, 'Prediksi Berhasil dilakukan');
              if (diagnosa.diagnosis != null) {
                Timer(const Duration(seconds: 2), () {
                  ref.invalidate(getResultDataDiagnosaProvider);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const PredictResultScreen(),
                      maintainState: true,
                      fullscreenDialog: true,
                    ),
                  ).then((_) {
                    ref.read(loadingProvider.notifier).state = false;
                    ref.read(loaderDiagnosa.notifier).state = false;
                  });
                });
              }
            } else {
              showErrorSnackbar(context, message);
            }
          }
        } catch (error) {
          logger.d('Gagal memproses gambar: $error');

          if (context.mounted) {
            showErrorSnackbar(context, 'Gagal memproses gambar: $error');
          }
        } finally {
          // Nonaktifkan loading
          loadingNotifier.state = false;
        }
      } else {
        logger.d('Tidak ada file yang dipilih');

        if (context.mounted) {
          showErrorSnackbar(context, 'Tidak ada file yang dipilih');
        }
      }
    } catch (error) {
      logger.d('Gagal mengunggah gambar: $error');

      if (context.mounted) {
        showErrorSnackbar(context, 'Gagal mengunggah gambar: $error');
      }
    } finally {
      // Pastikan loading dinonaktifkan
      loadingNotifier.state = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final diagnosa = ref.watch(getResultDataDiagnosaProvider('terbaru_list'));
    final screenWidth = MediaQuery.sizeOf(context).width;
    final heroImageWidth = math.min(screenWidth * 0.32, 140.0);

    return Scaffold(
      backgroundColor: const Color(0xFFE8E8E8),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(getResultDataDiagnosaProvider('terbaru_list'));
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(
                      top: 20.0, left: 20.0, right: 20.0),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.all(Radius.circular(20.0)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Image(
                          image: const AssetImage('assets/images/chatting.png'),
                          fit: BoxFit.contain,
                          width: heroImageWidth,
                        ),
                        const Gap(10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Deteksi',
                                style: GoogleFonts.poppins(
                                  color: Colors.black,
                                  fontSize: 22,
                                  height: 1.0,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'Penyakit Daun.',
                                style: GoogleFonts.poppins(
                                  color: Colors.black,
                                  fontSize: 22,
                                  height: 1.15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Gap(6),
                              Text(
                                'Deteksi penyakit daun kopi dengan menggunakan scanner dan analisis solusi dan diagnosa penyakit.',
                                style: GoogleFonts.poppins(
                                  color: Colors.black,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.normal,
                                ),
                              ),
                              const Gap(10),
                              Consumer(builder: (context, ref, _) {
                                final isLoadingCam = ref.watch(loaderDiagnosa);
                                return ElevatedButton.icon(
                                  onPressed: isLoadingCam
                                      ? null
                                      : () async {
                                          await openCameraPicker(context, ref);
                                        },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF171717),
                                    foregroundColor: Colors.white,
                                    minimumSize: const Size(100, 42),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 8),
                                    elevation: 4,
                                    shadowColor:
                                        Colors.black.withValues(alpha: 0.4),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                  ),
                                  icon: isLoadingCam
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const IqacsIcon(
                                          IqacsIconType.scan,
                                          size: 20,
                                          color: Colors.white,
                                        ),
                                  label: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      isLoadingCam
                                          ? 'Sedang Upload...'
                                          : 'Buka Kamera',
                                      maxLines: 1,
                                      style: GoogleFonts.poppins(
                                        color: Colors.white,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(
                      top: 10.0, left: 20.0, right: 20.0, bottom: 10.0),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.all(Radius.circular(20.0)),
                    child: Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.all(Radius.circular(20.0)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                            child: Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: const Color(0xFFEAF2EC),
                                borderRadius: BorderRadius.circular(16),
                                border:
                                    Border.all(color: const Color(0xFFD5E1D8)),
                              ),
                              child: const Center(
                                child: IqacsIcon(
                                  IqacsIconType.upload,
                                  size: 26,
                                  color: Color(0xFF1B6B3A),
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding:
                                const EdgeInsets.only(left: 20.0, right: 16.0),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Upload Foto Daun',
                                style: GoogleFonts.poppins(
                                  color: Colors.black,
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding:
                                const EdgeInsets.only(left: 20.0, right: 16.0),
                            child: Text(
                              'Upload foto daun bisa secara tunggal atau upload banyak foto sekaligus untuk analisis batch yang lebih cepat dan efisien.',
                              style: GoogleFonts.poppins(
                                color: Colors.black,
                                fontSize: 14,
                                fontWeight: FontWeight.normal,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(20.0),
                            child: Consumer(
                              builder: (context, ref, _) {
                                final isLoading = ref.watch(loadingProvider);
                                return SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton.icon(
                                    onPressed: isLoading
                                        ? null
                                        : () => openFilePicker(context, ref),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFBFFA01),
                                      foregroundColor: Colors.black,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 12),
                                      minimumSize: const Size(0, 56),
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                    ),
                                    icon: isLoading
                                        ? const SizedBox(
                                            width: 24,
                                            height: 24,
                                            child: CircularProgressIndicator(
                                              color: Colors.black,
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : const IqacsIcon(
                                            IqacsIconType.folder,
                                            size: 22,
                                            color: Color(0xFF132016),
                                          ),
                                    label: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        isLoading
                                            ? 'Sedang Upload...'
                                            : 'Buka Folder',
                                        maxLines: 1,
                                        style: GoogleFonts.poppins(
                                          color: Colors.black,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(
                      left: 20.0, right: 20.0, bottom: 10.0),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20.0),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.all(Radius.circular(20.0)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Diagnosa terbaru',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  color: Colors.black,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            diagnosa.when(
                              error: (_, __) => Text(
                                '0 Items',
                                style: GoogleFonts.poppins(
                                  color: Colors.red,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              loading: () => Shimmer.fromColors(
                                baseColor: Colors.grey[300]!,
                                highlightColor: Colors.grey[100]!,
                                child: Container(
                                  width: 48,
                                  height: 16,
                                  margin:
                                      const EdgeInsets.symmetric(vertical: 8.0),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    color: Colors.grey[300],
                                  ),
                                ),
                              ),
                              data: (data) {
                                final countData =
                                    data is SuccessListResponsePredict
                                        ? math.min(data.data.length, 5)
                                        : 0;
                                return Text(
                                  '$countData Items',
                                  style: GoogleFonts.poppins(
                                    color: const Color(0xFF7B889B),
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                        const Gap(18),
                        diagnosa.when(
                          data: (data) {
                            if (data is SuccessListResponsePredict) {
                              final diagnosaList = data.data.take(5).toList();

                              if (diagnosaList.isEmpty) {
                                return const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 12),
                                  child: Center(child: Text('Data kosong!')),
                                );
                              }

                              return Column(
                                children: diagnosaList.map((item) {
                                  final accuracy = (double.tryParse(
                                              item.keakuratan
                                                  .replaceAll('%', '')) ??
                                          0.0)
                                      .toStringAsFixed(2);
                                  return InkWell(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              DetailAnalyticScreen(
                                            id: item.id.toString(),
                                          ),
                                          maintainState: true,
                                          fullscreenDialog: true,
                                        ),
                                      ).then((_) {
                                        ref
                                            .read(loadingProvider.notifier)
                                            .state = false;
                                        ref
                                            .read(loaderDiagnosa.notifier)
                                            .state = false;
                                      });
                                    },
                                    child: Container(
                                      width: double.infinity,
                                      decoration: const BoxDecoration(
                                        color: Colors.white,
                                      ),
                                      margin: const EdgeInsets.symmetric(
                                          vertical: 8.0),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            child: Image.network(
                                              '${ApiConstants.fotoDiagnosaPath}${item.file}',
                                              width: 68,
                                              height: 68,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, __, ___) =>
                                                  Container(
                                                width: 68,
                                                height: 68,
                                                color: const Color(0xFFE8E8E8),
                                                child: const Icon(
                                                  Icons.image_not_supported_outlined,
                                                  color: Color(0xFF7B889B),
                                                ),
                                              ),
                                            ),
                                          ),
                                          const Gap(12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  '(${item.id}) ${_titleCase(item.diagnosa)}',
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: GoogleFonts.poppins(
                                                    color: Colors.black,
                                                    fontSize: 17,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  '$accuracy% Accuracy',
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: GoogleFonts.poppins(
                                                    color:
                                                        const Color(0xFF7B889B),
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  timeago.format(
                                                    item.createdAt,
                                                    locale: 'id',
                                                  ),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: GoogleFonts.poppins(
                                                    color:
                                                        const Color(0xFF7B889B),
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const Gap(8),
                                          InkWell(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            onTap: () async {
                                              final idDiagnosa = item.id;
                                              if (idDiagnosa <= 0) {
                                                showErrorSnackbar(context,
                                                    'Gagal menghapus data');
                                                return;
                                              }
                                              try {
                                                final deleteData = await ref.read(
                                                    deleteDiagnosaProvider(
                                                            idDiagnosa)
                                                        .future);

                                                if (deleteData.status ==
                                                    'success') {
                                                  ref.invalidate(
                                                      getResultDataDiagnosaProvider);
                                                  if (context.mounted) {
                                                    showSuccessSnackbar(
                                                      context,
                                                      'Data berhasil dihapus: $idDiagnosa',
                                                    );
                                                  }
                                                } else if (context.mounted) {
                                                  showErrorSnackbar(
                                                    context,
                                                    'Gagal menghapus data: ${deleteData.message}',
                                                  );
                                                }
                                              } catch (e) {
                                                if (context.mounted) {
                                                  showErrorSnackbar(context,
                                                      'Error terjadi: $e');
                                                }
                                              }
                                            },
                                            child: Container(
                                              width: 40,
                                              height: 40,
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFFEF2F2),
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                              child: const Icon(
                                                Icons.delete_rounded,
                                                color: Color(0xFFF55858),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }).toList(),
                              );
                            } else if (data is ErrorResponsePredict) {
                              return Column(
                                children: [
                                  Text(
                                    data.message,
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.poppins(
                                      color: Colors.red,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  TextButton(
                                    onPressed: () => ref.invalidate(
                                        getResultDataDiagnosaProvider(
                                            'terbaru_list')),
                                    child: const Text('Coba Lagi'),
                                  ),
                                ],
                              );
                            } else {
                              return const Text('Data kosong!');
                            }
                          },
                          error: (error, stackTrace) => Column(
                            children: [
                              const Text('Gagal memuat diagnosa terbaru.'),
                              TextButton(
                                onPressed: () => ref.invalidate(
                                    getResultDataDiagnosaProvider(
                                        'terbaru_list')),
                                child: const Text('Coba Lagi'),
                              ),
                            ],
                          ),
                          loading: () => Column(
                            children: List.generate(
                              5,
                              (index) => Shimmer.fromColors(
                                baseColor: Colors.grey[300]!,
                                highlightColor: Colors.grey[100]!,
                                child: Container(
                                  width: double.infinity,
                                  height: 76,
                                  margin:
                                      const EdgeInsets.symmetric(vertical: 8.0),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    color: Colors.grey[300],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(
                      left: 20.0, right: 20.0, bottom: 20.0),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AnalyticScreen(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        minimumSize: const Size(0, 56),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      icon: const IqacsIcon(
                        IqacsIconType.history,
                        size: 22,
                        color: Colors.white,
                      ),
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Lihat Semua Riwayat',
                          maxLines: 1,
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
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
