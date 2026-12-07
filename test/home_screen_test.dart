import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iqacs/models/model_monicontrollings.dart';
import 'package:iqacs/models/model_pengguna.dart';
import 'package:iqacs/models/model_weather.dart';
import 'package:iqacs/models/res/res_model_pengguna.dart';
import 'package:iqacs/providers/filter_sensor_provider.dart';
import 'package:iqacs/providers/get_temp_humidity_provider.dart';
import 'package:iqacs/providers/page_provider.dart' as page_nav;
import 'package:iqacs/providers/user_provider.dart';
import 'package:iqacs/providers/weather_provider.dart';
import 'package:iqacs/screens/home_screen.dart';
import 'package:iqacs/widgets/custom_button_nav.dart';
import 'package:iqacs/widgets/custom_card.dart';

class _DiskAssetBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    final file = File(key);
    if (await file.exists()) {
      final bytes = await file.readAsBytes();
      return ByteData.sublistView(bytes);
    }
    if (key == 'AssetManifest.bin') {
      final data =
          const StandardMessageCodec().encodeMessage(<String, Object?>{});
      return data!;
    }
    if (key == 'AssetManifest.json') {
      return ByteData.sublistView(Uint8List.fromList('{}'.codeUnits));
    }
    throw FlutterError('Asset not found: $key');
  }
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  final mockUser = ResModelPengguna(
    status: 'success',
    message: 'ok',
    pengguna: Pengguna(
      id: 1,
      nama: 'Agung Kurniawan Pratama',
      alamat: 'Darsono, Jember',
      deskripsi: 'Pengelola Greenhouse Kopi',
      foto: null,
      idUser: 1,
    ),
  );

  final mockWeather = WeatherModel(
    temperature: 24.5,
    feelsLike: 25.0,
    tempMin: 22.0,
    tempMax: 27.0,
    humidity: 75,
  );

  final mockSensor1 = Monicontrolling(
    id: 1,
    idAlat: 1,
    nilaiHumidity: 68.4,
    nilaiTemperature: 25.3,
    createdAt: DateTime(2026, 12, 2),
    updatedAt: DateTime(2026, 12, 2),
  );

  final mockSensor2 = Monicontrolling(
    id: 2,
    idAlat: 2,
    nilaiHumidity: 81.2,
    nilaiTemperature: 29.1,
    createdAt: DateTime(2026, 12, 2),
    updatedAt: DateTime(2026, 12, 2),
  );

  Future<void> pumpHome(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    double textScale = 1.0,
    Stream<WeatherModel>? weatherStream,
    Stream<Monicontrolling>? sensor1Stream,
    Stream<Monicontrolling>? sensor2Stream,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: _DiskAssetBundle(),
        child: ProviderScope(
          overrides: [
            selectedIndexProvider.overrideWith((ref) => 0),
            switchStateProvider.overrideWith((ref) => false),
            page_nav.selectedIndexProvider.overrideWith((ref) => 0),
            page_nav.pageControllerProvider
                .overrideWith((ref) => PageController()),
            getDataPenggunaProvider.overrideWith((ref) async => mockUser),
            weatherProvider(CustomMainCard.city).overrideWith(
              (ref) => weatherStream ?? Stream.value(mockWeather),
            ),
            sensorDataApiProvider(1).overrideWith(
              (ref) => sensor1Stream ?? Stream.value(mockSensor1),
            ),
            sensorDataApiProvider(2).overrideWith(
              (ref) => sensor2Stream ?? Stream.value(mockSensor2),
            ),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ThemeData(splashFactory: InkRipple.splashFactory),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(textScale),
              ),
              child: child!,
            ),
            home: const HomeScreen(),
          ),
        ),
      ),
    );
  }

  testWidgets('HomeScreen renders original design and switches devices',
      (tester) async {
    await pumpHome(tester);
    await tester.pumpAndSettle();

    expect(find.textContaining('Pagi, Agung'), findsOneWidget);
    expect(find.text('24.50 °C'), findsOneWidget);
    expect(find.text('IDEAL TEMP'), findsOneWidget);
    expect(find.text('75.00 % / IDEAL'), findsOneWidget);

    expect(find.text('Alat 1'), findsOneWidget);
    expect(find.text('25.30 ° C'), findsOneWidget);
    expect(find.text('68.40 %'), findsOneWidget);
    expect(find.text('Penyemprotan Manual'), findsOneWidget);
    expect(find.text('Lihat Laporan'), findsOneWidget);

    await tester.tap(find.text('Alat 2'));
    await tester.pumpAndSettle();

    expect(find.text('29.10 ° C'), findsOneWidget);
    expect(find.text('81.20 %'), findsOneWidget);
  });

  testWidgets('no overflow on compact phone (360x640) with 1.3x font scale',
      (tester) async {
    await pumpHome(
      tester,
      size: const Size(360, 640),
      textScale: 1.3,
    );
    await tester.pumpAndSettle();

    expect(find.text('24.50 °C'), findsOneWidget);
    expect(find.text('25.30 ° C'), findsOneWidget);
    expect(find.text('Penyemprotan Manual'), findsOneWidget);
    expect(find.text('Lihat Laporan'), findsOneWidget);
  });

  testWidgets('no overflow on ultra-compact screen (320x640) at 1.5x scale',
      (tester) async {
    await pumpHome(
      tester,
      size: const Size(320, 640),
      textScale: 1.5,
    );
    await tester.pumpAndSettle();

    expect(find.text('24.50 °C'), findsOneWidget);
    expect(find.text('25.30 ° C'), findsOneWidget);
    expect(find.text('Lihat Laporan'), findsOneWidget);
  });

  testWidgets('no overflow on tablet (768x1024)', (tester) async {
    await pumpHome(tester, size: const Size(768, 1024));
    await tester.pumpAndSettle();

    expect(find.text('24.50 °C'), findsOneWidget);
    expect(find.text('25.30 ° C'), findsOneWidget);
  });

  testWidgets('loading shimmer states render cleanly without overflow at 360x640',
      (tester) async {
    final weatherCtrl = StreamController<WeatherModel>();
    final sensorCtrl = StreamController<Monicontrolling>();
    addTearDown(weatherCtrl.close);
    addTearDown(sensorCtrl.close);

    await pumpHome(
      tester,
      size: const Size(360, 640),
      textScale: 1.3,
      weatherStream: weatherCtrl.stream,
      sensor1Stream: sensorCtrl.stream,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('error states render cleanly with retry buttons without overflow',
      (tester) async {
    await pumpHome(
      tester,
      size: const Size(360, 640),
      textScale: 1.3,
      weatherStream: Stream.error(Exception('network down')),
      sensor1Stream: Stream.error(Exception('Token tidak ditemukan')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Gagal memuat data cuaca Darsono.'), findsOneWidget);
    expect(find.text('Gagal memuat data suhu & kelembapan Alat 1.'),
        findsOneWidget);
    expect(find.text('Coba Lagi'), findsNWidgets(2));
  });

  testWidgets(
      'CustomBottomNavigationBarWidget stays above system gesture bar, keeps active outline icon, and jumps cleanly from menu 1 to menu 4',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final pageController = PageController();
    addTearDown(pageController.dispose);

    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: _DiskAssetBundle(),
        child: ProviderScope(
          overrides: [
            page_nav.selectedIndexProvider.overrideWith((ref) => 0),
            page_nav.pageControllerProvider.overrideWith((ref) => pageController),
          ],
          child: MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 800),
              padding: EdgeInsets.only(bottom: 34),
            ),
            child: MaterialApp(
              home: Scaffold(
                body: PageView(
                  controller: pageController,
                  children: const [
                    Center(child: Text('Tab 1')),
                    Center(child: Text('Tab 2')),
                    Center(child: Text('Tab 3')),
                    Center(child: Text('Tab 4')),
                  ],
                ),
                bottomNavigationBar: const CustomBottomNavigationBarWidget(),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final navRect =
        tester.getRect(find.byType(CustomBottomNavigationBarWidget));
    // SafeArea(top: false) + bottom padding (12) keeps bar strictly above 34px gesture area.
    final barBox = tester.getRect(find.byWidgetPredicate(
      (w) =>
          w is Container &&
          w.decoration is BoxDecoration &&
          (w.decoration! as BoxDecoration).color == const Color(0xFF171717),
    ));
    expect(barBox.bottom, lessThanOrEqualTo(navRect.bottom - 34));

    final originalActiveIcon = tester.widget<Image>(
      find.byWidgetPredicate(
        (w) =>
            w is Image &&
            w.image is AssetImage &&
            (w.image as AssetImage).assetName == 'assets/icons/home-green.png' &&
            w.color == null,
      ),
    );
    expect(originalActiveIcon.color, isNull);

    final outlineIcons = find.byWidgetPredicate(
      (w) =>
          w is Image &&
          w.image is AssetImage &&
          (w.image as AssetImage).assetName == 'assets/icons/home-green.png' &&
          w.color == Colors.black &&
          w.colorBlendMode == BlendMode.srcIn,
    );
    expect(outlineIcons, findsNWidgets(8));

    final userNavIcon = find.byWidgetPredicate(
      (w) =>
          w is Image &&
          w.image is AssetImage &&
          (w.image as AssetImage).assetName == 'assets/icons/user-white.png',
    );
    await tester.tap(userNavIcon);
    await tester.pumpAndSettle();
    expect(find.text('Tab 4'), findsOneWidget);
  });

  test('models parse numeric, string, and Open-Meteo payloads safely', () {
    final openMeteo = WeatherModel.fromOpenMeteoJson({
      'current': {
        'temperature_2m': 26.4,
        'apparent_temperature': 27.1,
        'relative_humidity_2m': 78,
      },
      'daily': {
        'temperature_2m_min': [21.5],
        'temperature_2m_max': [30.2],
      },
    });
    expect(openMeteo.temperature, 26.4);
    expect(openMeteo.humidity, 78);
    expect(openMeteo.tempMin, 21.5);
    expect(openMeteo.tempMax, 30.2);

    final sensor = Monicontrolling.fromJson({
      'id': '3',
      'id_alat': '2',
      'nilai_humidity': '72.5',
      'nilai_temperature': 24,
      'created_at': '2026-12-02T09:00:00Z',
      'updated_at': '2026-12-02T09:05:00Z',
    });
    expect(sensor.id, 3);
    expect(sensor.idAlat, 2);
    expect(sensor.nilaiHumidity, 72.5);
    expect(sensor.nilaiTemperature, 24.0);
  });
}
