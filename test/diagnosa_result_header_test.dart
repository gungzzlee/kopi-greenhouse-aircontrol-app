import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iqacs/models/model_data_predict.dart';
import 'package:iqacs/widgets/gemini_markdown_view.dart';

void main() {
  testWidgets(
    'DiagnosaResultHeader renders long title and accuracy without overflow on compact screens',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final now = DateTime(2026, 1, 1);
      final response = SuccessResponsePredict(
        status: 'success',
        data: DataPredict(
          id: 142,
          idUser: 1,
          file: 'leaf.jpg',
          diagnosa: 'rust',
          keakuratan: '96.85%',
          deskripsi: 'Deskripsi singkat',
          createdAt: now,
          updatedAt: now,
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 640),
              textScaler: TextScaler.linear(1.3),
            ),
            child: Scaffold(
              body: Padding(
                padding: const EdgeInsets.all(20),
                child: DiagnosaResultHeader(
                  diagnosaAsync: AsyncValue.data(response),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('(142) Karat Daun (Rust)'), findsOneWidget);
      expect(find.text('Akurasi: 96.85%'), findsOneWidget);
    },
  );
}
