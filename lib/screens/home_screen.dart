import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:iqacs/providers/filter_sensor_provider.dart';
import 'package:iqacs/providers/get_temp_humidity_provider.dart';
import 'package:iqacs/providers/user_provider.dart';
import 'package:iqacs/providers/weather_provider.dart';
import 'package:iqacs/widgets/custom_appbar.dart';
import 'package:iqacs/widgets/custom_card.dart';
import 'package:iqacs/widgets/custom_filter.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: RefreshIndicator(
          color: const Color(0xFF171717),
          onRefresh: () async {
            final deviceId = ref.read(selectedIndexProvider) + 1;
            ref.invalidate(getDataPenggunaProvider);
            ref.invalidate(weatherProvider(CustomMainCard.city));
            ref.invalidate(sensorDataApiProvider(deviceId));
          },
          child: const SingleChildScrollView(
            physics: AlwaysScrollableScrollPhysics(),
            child: Padding(
              padding: EdgeInsets.all(14.0),
              child: Column(
                children: [
                  CustomAppbar(),
                  Gap(20),
                  CustomMainCard(),
                  Gap(20),
                  CustomFilterSuhuInformation(),
                  Gap(20),
                  CustomCardSuhu(),
                  Gap(10),
                  HomeResponsivePair(
                    spacing: 10.0,
                    first: CustomCardSprayer(),
                    second: CustomCardReportInformation(),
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
