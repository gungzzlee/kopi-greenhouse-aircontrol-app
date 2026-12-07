import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iqacs/constants/api_constant.dart';
import 'package:iqacs/models/model_monicontrollings.dart';
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

final logger = Logger();

final dioProvider = Provider((ref) {
  final dio = Dio(
    BaseOptions(
      responseType: ResponseType.json,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );
  return dio;
});

Map<String, dynamic>? _extractSensorPayload(dynamic raw) {
  if (raw is Map<String, dynamic>) {
    final nested = raw['data'];
    if (nested is Map<String, dynamic>) return nested;
    if (nested is List && nested.isNotEmpty && nested.first is Map) {
      return Map<String, dynamic>.from(nested.first as Map);
    }
    if (raw.containsKey('nilai_temperature') ||
        raw.containsKey('nilai_humidity')) {
      return raw;
    }
  } else if (raw is List && raw.isNotEmpty && raw.first is Map) {
    return Map<String, dynamic>.from(raw.first as Map);
  }
  return null;
}

final sensorDataApiProvider =
    StreamProvider.family<Monicontrolling, int>((ref, id) {
  final dio = ref.watch(dioProvider);
  final controller = StreamController<Monicontrolling>();
  Timer? timer;
  var closed = false;
  var inFlight = false;

  Future<void> poll() async {
    if (closed || inFlight) return;
    inFlight = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');

      if (token == null || token.isEmpty) {
        throw Exception('Token tidak ditemukan');
      }

      final response = await dio.get(
        '${ApiConstants.getDataTempHumidityEndpoint}$id',
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        ),
      );

      logger.d('Sensor response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final payload = _extractSensorPayload(response.data);
        if (payload != null) {
          if (!closed) controller.add(Monicontrolling.fromJson(payload));
        } else {
          throw const FormatException('Format data sensor tidak sesuai');
        }
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          error: 'Failed to load sensor data: ${response.statusCode}',
        );
      }
    } catch (e, st) {
      logger.e('Error loading sensor data: $e');
      if (!closed) controller.addError(e, st);
    } finally {
      inFlight = false;
    }
  }

  void cleanup() {
    if (closed) return;
    closed = true;
    timer?.cancel();
    if (!controller.isClosed) {
      controller.close();
    }
  }

  ref.onDispose(cleanup);
  controller.onCancel = cleanup;

  poll();
  timer = Timer.periodic(const Duration(seconds: 5), (_) => poll());

  return controller.stream;
});
