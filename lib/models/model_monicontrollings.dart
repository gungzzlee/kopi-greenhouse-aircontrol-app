class Monicontrolling {
  final int id;
  final int idAlat;
  final double nilaiHumidity;
  final double nilaiTemperature;
  final DateTime createdAt;
  final DateTime updatedAt;

  Monicontrolling({
    required this.id,
    required this.idAlat,
    required this.nilaiHumidity,
    required this.nilaiTemperature,
    required this.createdAt,
    required this.updatedAt,
  });

  static int _asInt(dynamic value, [int fallback = 0]) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? fallback;
    return fallback;
  }

  static double _asDouble(dynamic value, [double fallback = 0.0]) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? fallback;
    return fallback;
  }

  static DateTime _asDateTime(dynamic value) {
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value) ?? DateTime.now();
    }
    return DateTime.now();
  }

  factory Monicontrolling.fromJson(Map<String, dynamic> json) {
    return Monicontrolling(
      id: _asInt(json['id']),
      idAlat: _asInt(json['id_alat']),
      nilaiHumidity: _asDouble(json['nilai_humidity']),
      nilaiTemperature: _asDouble(json['nilai_temperature']),
      createdAt: _asDateTime(json['created_at']),
      updatedAt: _asDateTime(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'id_alat': idAlat,
      'nilai_humidity': nilaiHumidity,
      'nilai_temperature': nilaiTemperature,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
