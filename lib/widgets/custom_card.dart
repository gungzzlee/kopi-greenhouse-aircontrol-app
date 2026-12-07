import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iqacs/functions/notification_func.dart';
import 'package:iqacs/functions/shimmer_card.dart';
import 'package:iqacs/functions/snackbar_func.dart';
import 'package:iqacs/providers/filter_sensor_provider.dart';
import 'package:iqacs/providers/get_temp_humidity_provider.dart';
import 'package:iqacs/providers/page_provider.dart' as page_nav;
import 'package:iqacs/providers/weather_provider.dart';
import 'package:logger/logger.dart';
import 'package:shimmer/shimmer.dart';

/// Places two cards side-by-side with equal stretched height when space
/// allows, or stacks them vertically on compact / scaled screens to avoid overflow.
class HomeResponsivePair extends StatelessWidget {
  final Widget first;
  final Widget second;
  final double spacing;

  const HomeResponsivePair({
    super.key,
    required this.first,
    required this.second,
    this.spacing = 10.0,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(1.0);
        final stackVertically = constraints.maxWidth < 300 ||
            (textScale > 1.45 && constraints.maxWidth < 380);

        if (stackVertically) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              first,
              SizedBox(height: spacing),
              second,
            ],
          );
        }

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: first),
              SizedBox(width: spacing),
              Expanded(child: second),
            ],
          ),
        );
      },
    );
  }
}

class _HomeErrorCard extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _HomeErrorCard({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      decoration: const BoxDecoration(
        color: Color(0xFFE8E8E8),
        borderRadius: BorderRadius.all(Radius.circular(20.0)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: Color(0xFF171717)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: GoogleFonts.poppins(
                color: const Color(0xFF171717),
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            style: TextButton.styleFrom(
              backgroundColor: const Color(0xFFBFFA01),
              foregroundColor: const Color(0xFF171717),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            onPressed: onRetry,
            child: Text(
              'Coba Lagi',
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CustomMainCard extends ConsumerWidget {
  const CustomMainCard({super.key});

  static const city = 'Darsono,Jember';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weatherValue = ref.watch(weatherProvider(city));

    return weatherValue.when(
      data: (weather) {
        final roundedTemp =
            double.parse(weather.temperature.toStringAsFixed(2));
        final isIdealTemp = roundedTemp >= 23.00 && roundedTemp <= 26.00;
        final isIdealHumidity =
            weather.humidity >= 60 && weather.humidity <= 90;
        final iconSize =
            math.min(MediaQuery.sizeOf(context).width / 3.8, 108.0);

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20.0),
          decoration: const BoxDecoration(
            color: Color(0xFFBFFA01),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 10,
                offset: Offset(0, 5),
              ),
            ],
            borderRadius: BorderRadius.all(Radius.circular(20.0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            '${weather.temperature.toStringAsFixed(2)} °C',
                            style: GoogleFonts.poppins(
                              color: const Color(0xFF171717),
                              fontSize: 50,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            isIdealTemp ? 'IDEAL TEMP' : 'TIDAK IDEAL',
                            style: GoogleFonts.poppins(
                              color: const Color(0xFF171717),
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        'assets/icons/weather-black.png',
                        width: iconSize,
                        fit: BoxFit.contain,
                      ),
                      Text(
                        'Darsono',
                        style: GoogleFonts.poppins(
                          color: const Color(0xFF171717),
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const Gap(20),
              LayoutBuilder(
                builder: (context, constraints) {
                  final textScale = MediaQuery.textScalerOf(context).scale(1.0);
                  final compact = constraints.maxWidth < 260 ||
                      (textScale > 1.45 && constraints.maxWidth < 340);

                  final humidityCol = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Kelembapan',
                        style: GoogleFonts.poppins(
                          color: const Color(0xFF171717),
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Gap(5),
                      Text(
                        '${weather.humidity.toStringAsFixed(2)} % / ${isIdealHumidity ? 'IDEAL' : 'TIDAK IDEAL'}',
                        softWrap: true,
                        style: GoogleFonts.poppins(
                          color: const Color(0xFF171717),
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  );

                  final idealCol = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Suhu Ideal',
                        style: GoogleFonts.poppins(
                          color: const Color(0xFF171717),
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Gap(5),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 5,
                        children: [
                          Text(
                            '23° C',
                            style: GoogleFonts.poppins(
                              color: const Color(0xFF171717),
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const Icon(
                            Icons.arrow_upward,
                            color: Color(0xFF171717),
                            size: 20,
                          ),
                          Text(
                            '26° C',
                            style: GoogleFonts.poppins(
                              color: const Color(0xFF171717),
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  );

                  if (compact) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        humidityCol,
                        const Gap(14),
                        idealCol,
                      ],
                    );
                  }

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: humidityCol),
                      const Gap(16),
                      Expanded(child: idealCol),
                    ],
                  );
                },
              ),
            ],
          ),
        );
      },
      error: (error, stackTrace) {
        return _HomeErrorCard(
          message: 'Gagal memuat data cuaca Darsono.',
          onRetry: () => ref.invalidate(weatherProvider(city)),
        );
      },
      loading: () {
        return Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20.0),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black12.withValues(alpha: 0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
              borderRadius: const BorderRadius.all(Radius.circular(20.0)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FractionallySizedBox(
                            widthFactor: 0.65,
                            child: Container(
                              height: 40,
                              color: Colors.grey[300],
                            ),
                          ),
                          const SizedBox(height: 10),
                          FractionallySizedBox(
                            widthFactor: 0.5,
                            child: Container(
                              height: 20,
                              color: Colors.grey[300],
                            ),
                          ),
                          const SizedBox(height: 10),
                          FractionallySizedBox(
                            widthFactor: 0.8,
                            child: Container(
                              height: 15,
                              color: Colors.grey[300],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Container(
                      width: 88,
                      height: 80,
                      color: Colors.grey[300],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FractionallySizedBox(
                            widthFactor: 0.7,
                            child: Container(
                              height: 20,
                              color: Colors.grey[300],
                            ),
                          ),
                          const SizedBox(height: 5),
                          FractionallySizedBox(
                            widthFactor: 0.55,
                            child: Container(
                              height: 15,
                              color: Colors.grey[300],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FractionallySizedBox(
                            widthFactor: 0.7,
                            child: Container(
                              height: 20,
                              color: Colors.grey[300],
                            ),
                          ),
                          const SizedBox(height: 5),
                          FractionallySizedBox(
                            widthFactor: 0.65,
                            child: Container(
                              height: 15,
                              color: Colors.grey[300],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class CustomCardSuhu extends ConsumerWidget {
  const CustomCardSuhu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = ref.watch(selectedIndexProvider);
    final deviceId = selectedIndex + 1;
    final selectedSensorData = ref.watch(sensorDataApiProvider(deviceId));

    return selectedSensorData.when(
      data: (data) {
        return HomeResponsivePair(
          spacing: 10.0,
          first: _SensorInfoCard(
            iconPath: 'assets/images/suhu.png',
            valueText: '${data.nilaiTemperature.toStringAsFixed(2)} ° C',
            label: 'Suhu',
            idealText: 'Ideal: 18° C - 28° C',
          ),
          second: _SensorInfoCard(
            iconPath: 'assets/images/kelembapan.png',
            valueText: '${data.nilaiHumidity.toStringAsFixed(2)} %',
            label: 'Kelembapan',
            idealText: 'Ideal: 22.50 % - 27.50 %',
          ),
        );
      },
      loading: () => cardInformationSuhuHomeShimmerEffect(),
      error: (error, stack) {
        final raw = error.toString();
        final message = raw.contains('Token')
            ? 'Sesi login tidak ditemukan, silakan login ulang.'
            : 'Gagal memuat data suhu & kelembapan Alat $deviceId.';
        return _HomeErrorCard(
          message: message,
          onRetry: () => ref.invalidate(sensorDataApiProvider(deviceId)),
        );
      },
    );
  }
}

class _SensorInfoCard extends StatelessWidget {
  final String iconPath;
  final String valueText;
  final String label;
  final String idealText;

  const _SensorInfoCard({
    required this.iconPath,
    required this.valueText,
    required this.label,
    required this.idealText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14.0),
      decoration: const BoxDecoration(
        color: Color(0xFFE8E8E8),
        borderRadius: BorderRadius.all(Radius.circular(20.0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipOval(
            child: Container(
              width: 50,
              height: 50,
              padding: const EdgeInsets.all(5.0),
              decoration: const BoxDecoration(
                color: Color(0xFF171717),
              ),
              child: Center(
                child: Image.asset(
                  iconPath,
                  width: 30,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              valueText,
              style: GoogleFonts.poppins(
                color: const Color(0xFF171717),
                fontSize: 34,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        color: const Color(0xFF171717),
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.arrow_right_alt,
                    color: Color(0xFF171717),
                    size: 20,
                  ),
                ],
              ),
              Text(
                idealText,
                softWrap: true,
                style: GoogleFonts.poppins(
                  color: const Color(0xFF171717),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class CustomCardSprayer extends ConsumerStatefulWidget {
  const CustomCardSprayer({super.key});

  @override
  ConsumerState<CustomCardSprayer> createState() => _CustomCardSprayerState();
}

class _CustomCardSprayerState extends ConsumerState<CustomCardSprayer> {
  final _logger = Logger();
  bool _isToggling = false;

  Future<void> _toggle(bool currentState) async {
    if (_isToggling) return;
    final newState = !currentState;
    setState(() => _isToggling = true);
    ref.read(switchStateProvider.notifier).state = newState;

    try {
      await ref.read(pumpApiProvider).togglePump();
      if (!mounted) return;
      final confirmed = ref.read(switchStateProvider);
      showNotificationSpraying(context, confirmed);
      _logger.d(confirmed ? 'Notifikasi: Pompa menyala' : 'Notifikasi: Pompa mati');
    } catch (e) {
      _logger.e('Error: $e');
      ref.read(switchStateProvider.notifier).state = currentState;
      if (mounted) {
        showErrorSnackbar(
          context,
          'Gagal mengubah status penyemprotan. Periksa koneksi server.',
        );
      }
    } finally {
      if (mounted) setState(() => _isToggling = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSwitchOn = ref.watch(switchStateProvider);

    return Container(
      padding: const EdgeInsets.all(14.0),
      decoration: const BoxDecoration(
        color: Color(0xFF171717),
        borderRadius: BorderRadius.all(Radius.circular(20.0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ClipOval(
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                  ),
                  child: Center(
                    child: Image.asset(
                      'assets/images/rain.png',
                      width: 30,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => _toggle(isSwitchOn),
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 150),
                  opacity: _isToggling ? 0.6 : 1.0,
                  child: Container(
                    width: 30,
                    height: 60,
                    padding: const EdgeInsets.all(2.0),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Stack(
                      children: [
                        AnimatedAlign(
                          duration: const Duration(milliseconds: 200),
                          alignment: isSwitchOn
                              ? Alignment.topCenter
                              : Alignment.bottomCenter,
                          child: Container(
                            width: 28,
                            height: 28,
                            margin: const EdgeInsets.symmetric(vertical: 1),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isSwitchOn
                                  ? Colors.blue
                                  : const Color(0xFF171717),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Penyemprotan Manual',
                softWrap: true,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Aktifkan ketika suhu masuk 29° C atau lebih!',
                softWrap: true,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class CustomCardReportInformation extends ConsumerWidget {
  const CustomCardReportInformation({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.all(14.0),
      decoration: const BoxDecoration(
        color: Color(0xFFE8E8E8),
        borderRadius: BorderRadius.all(Radius.circular(20.0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        mainAxisSize: MainAxisSize.min,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Catatan Monitoring & Controlling',
                softWrap: true,
                style: GoogleFonts.poppins(
                  color: const Color(0xFF171717),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Gap(8),
              Text(
                'Laporan daftar riwayat monitoring, controlling! dan cetak laporan.',
                softWrap: true,
                style: GoogleFonts.poppins(
                  color: const Color(0xFF171717),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextButton(
            style: TextButton.styleFrom(
              backgroundColor: const Color(0xFFBFFA01),
            ),
            onPressed: () {
              ref.read(page_nav.selectedIndexProvider.notifier).state = 2;
              final pageController = ref.read(page_nav.pageControllerProvider);
              if (pageController.hasClients) {
                ref.read(page_nav.programmaticNavTargetProvider.notifier).state =
                    null;
                pageController.jumpToPage(2);
              }
            },
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'Lihat Laporan',
                maxLines: 1,
                style: GoogleFonts.poppins(
                  color: const Color(0xFF171717),
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
