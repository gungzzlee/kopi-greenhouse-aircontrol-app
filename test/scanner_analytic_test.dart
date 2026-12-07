import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iqacs/models/model_data_predict.dart';
import 'package:iqacs/providers/diagnosa_provider.dart';
import 'package:iqacs/providers/forgot_password_provider.dart';
import 'package:iqacs/screens/analytic_screen.dart';
import 'package:iqacs/screens/scanner_screen.dart';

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

List<DataPredict> _makeItems(int count) {
  final labels = ['miner', 'phoma', 'nodisease', 'rust'];
  return List.generate(
    count,
    (i) => DataPredict(
      id: i + 1,
      idUser: 1,
      file: 'leaf_${i + 1}.jpg',
      diagnosa: labels[i % labels.length],
      keakuratan: '${90 + i}.5%',
      deskripsi: 'Deskripsi diagnosa ${i + 1}',
      createdAt: DateTime.now().subtract(Duration(minutes: i * 10)),
      updatedAt: DateTime.now().subtract(Duration(minutes: i * 10)),
    ),
  );
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets(
      'ScannerScreen limits Diagnosa terbaru to 5 items without overflow on 360x640 1.3x',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final sevenItems = _makeItems(7);

    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: _DiskAssetBundle(),
        child: ProviderScope(
          overrides: [
            loadingProvider.overrideWith((ref) => false),
            loaderDiagnosa.overrideWith((ref) => false),
            getResultDataDiagnosaProvider('terbaru_list').overrideWith(
              (ref) async => SuccessListResponsePredict(
                status: 'success',
                data: sevenItems,
              ),
            ),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: const TextScaler.linear(1.3),
              ),
              child: child!,
            ),
            home: const ScannerScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Diagnosa terbaru'), findsOneWidget);
    expect(find.text('5 Items'), findsOneWidget);
    expect(find.text('(1) Miner'), findsOneWidget);
    expect(find.text('(5) Miner'), findsOneWidget);
    expect(find.text('(6) Phoma'), findsNothing);
    expect(find.text('(7) Nodisease'), findsNothing);
  });

  testWidgets(
      'AnalyticScreen renders fewer than 10 items cleanly without overflow on 360x640 1.3x',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final threeItems = _makeItems(3);
    final mockResponse = SuccessListResponsePredict(
      status: 'success',
      data: threeItems,
    );

    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: _DiskAssetBundle(),
        child: ProviderScope(
          overrides: [
            getResultDataDiagnosaProvider('recent')
                .overrideWith((ref) async => mockResponse),
            getResultDataDiagnosaProvider('semua')
                .overrideWith((ref) async => mockResponse),
            getResultDataDiagnosaProvider('miner').overrideWith(
              (ref) async => SuccessListResponsePredict(
                status: 'success',
                data: [threeItems.first],
              ),
            ),
            getResultDataDiagnosaProvider('phoma').overrideWith(
              (ref) async => SuccessListResponsePredict(
                status: 'success',
                data: [threeItems[1]],
              ),
            ),
            getResultDataDiagnosaProvider('health').overrideWith(
              (ref) async => SuccessListResponsePredict(
                status: 'success',
                data: const [],
              ),
            ),
            getResultDataDiagnosaProvider('rust').overrideWith(
              (ref) async => SuccessListResponsePredict(
                status: 'success',
                data: const [],
              ),
            ),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: const TextScaler.linear(1.3),
              ),
              child: child!,
            ),
            home: const AnalyticScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Riwayat Analisis'), findsOneWidget);
    expect(find.text('Terbaru'), findsOneWidget);
    expect(find.text('(1) Miner, 90.50% Accuracy'), findsOneWidget);

    final nodiseaseTab = find.descendant(
      of: find.byType(TabBar),
      matching: find.text('Nodisease'),
    );
    await tester.ensureVisible(nodiseaseTab);
    await tester.pumpAndSettle();
    await tester.tap(nodiseaseTab);
    await tester.pumpAndSettle();
    expect(find.text('Data Kosong!'), findsOneWidget);
  });

  test('DataPredict.fromJson handles numeric keakuratan and string IDs safely',
      () {
    final parsed = DataPredict.fromJson({
      'id': '12',
      'id_user': '4',
      'file': 'sample.jpg',
      'diagnosa': 'miner',
      'keakuratan': 94.75,
      'deskripsi': null,
      'created_at': '2026-12-02T03:00:00.000000Z',
      'updated_at': '2026-12-02T03:00:00.000000Z',
    });
    expect(parsed.id, 12);
    expect(parsed.idUser, 4);
    expect(parsed.keakuratan, '94.75');
    expect(parsed.file, 'sample.jpg');
  });
}
