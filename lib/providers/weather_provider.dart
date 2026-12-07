import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iqacs/constants/api_constant.dart';
import 'package:iqacs/models/model_weather.dart';
import 'package:logger/logger.dart';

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

bool _hasConfiguredOpenWeatherKey() {
  final key = ApiConstants.openWeatherApiKey.trim();
  return key.isNotEmpty && key != 'YOUR_OPENWEATHER_API_KEY';
}

Future<WeatherModel> _fetchWeather(Dio dio, String city) async {
  if (_hasConfiguredOpenWeatherKey()) {
    try {
      final url = Uri.https(
        'api.openweathermap.org',
        '/data/2.5/weather',
        {
          'q': city,
          'appid': ApiConstants.openWeatherApiKey,
          'units': 'metric',
        },
      );
      final response = await dio.get(
        url.toString(),
        options: Options(headers: {'Content-Type': 'application/json'}),
      );
      if (response.statusCode == 200 && response.data is Map<String, dynamic>) {
        return WeatherModel.fromJson(response.data as Map<String, dynamic>);
      }
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status != 401 && status != 403) rethrow;
      logger.w('OpenWeather key ditolak ($status), beralih ke Open-Meteo.');
    }
  }

  // Fallback gratis tanpa API key untuk area Darsono, Jember.
  final openMeteoUrl = Uri.https(
    'api.open-meteo.com',
    '/v1/forecast',
    {
      'latitude': '-8.1135',
      'longitude': '113.7022',
      'current': 'temperature_2m,relative_humidity_2m,apparent_temperature',
      'daily': 'temperature_2m_max,temperature_2m_min',
      'timezone': 'Asia/Jakarta',
    },
  );
  final response = await dio.get(
    openMeteoUrl.toString(),
    options: Options(headers: {'Content-Type': 'application/json'}),
  );
  if (response.statusCode == 200 && response.data is Map<String, dynamic>) {
    return WeatherModel.fromOpenMeteoJson(
        response.data as Map<String, dynamic>);
  }
  throw const FormatException('Format respons cuaca tidak sesuai');
}

final weatherProvider =
    StreamProvider.family<WeatherModel, String>((ref, city) {
  final dio = ref.watch(dioProvider);
  final controller = StreamController<WeatherModel>();
  Timer? timer;
  var closed = false;
  var inFlight = false;

  Future<void> poll() async {
    if (closed || inFlight) return;
    inFlight = true;
    try {
      final weather = await _fetchWeather(dio, city);
      if (!closed) controller.add(weather);
    } catch (e, st) {
      logger.e('Error loading weather: $e');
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
  timer = Timer.periodic(const Duration(seconds: 30), (_) => poll());

  return controller.stream;
});
