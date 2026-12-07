class WeatherModel {
  final double temperature;
  final double feelsLike;
  final double tempMin;
  final double tempMax;
  final int humidity;

  WeatherModel({
    required this.temperature,
    required this.feelsLike,
    required this.tempMin,
    required this.tempMax,
    required this.humidity,
  });

  static double _asDouble(dynamic value, [double fallback = 0.0]) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? fallback;
    return fallback;
  }

  static int _asInt(dynamic value, [int fallback = 0]) {
    if (value is int) return value;
    if (value is num) return value.round();
    if (value is String) {
      return int.tryParse(value) ?? double.tryParse(value)?.round() ?? fallback;
    }
    return fallback;
  }

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    final main = (json['main'] as Map<String, dynamic>?) ?? const {};
    final temp = _asDouble(main['temp']);
    return WeatherModel(
      temperature: temp,
      feelsLike: _asDouble(main['feels_like'], temp),
      tempMin: _asDouble(main['temp_min'], temp),
      tempMax: _asDouble(main['temp_max'], temp),
      humidity: _asInt(main['humidity']),
    );
  }

  factory WeatherModel.fromOpenMeteoJson(Map<String, dynamic> json) {
    final current = (json['current'] as Map<String, dynamic>?) ?? const {};
    final daily = (json['daily'] as Map<String, dynamic>?) ?? const {};
    final minList = daily['temperature_2m_min'];
    final maxList = daily['temperature_2m_max'];
    final temp = _asDouble(current['temperature_2m']);

    return WeatherModel(
      temperature: temp,
      feelsLike: _asDouble(current['apparent_temperature'], temp),
      tempMin: (minList is List && minList.isNotEmpty)
          ? _asDouble(minList.first, temp)
          : temp,
      tempMax: (maxList is List && maxList.isNotEmpty)
          ? _asDouble(maxList.first, temp)
          : temp,
      humidity: _asInt(current['relative_humidity_2m']),
    );
  }
}
