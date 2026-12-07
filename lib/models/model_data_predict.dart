class ErrorResponsePredict {
  final String status;
  final String message;

  ErrorResponsePredict({required this.status, required this.message});

  factory ErrorResponsePredict.fromJson(Map<String, dynamic> json) {
    return ErrorResponsePredict(
      status: json['status'],
      message: json['message'],
    );
  }
}

class DataPredict {
  final int id;
  final int idUser;
  final String file;
  final String diagnosa;
  final String keakuratan;
  final String? deskripsi;
  final DateTime createdAt;
  final DateTime updatedAt;

  DataPredict({
    required this.id,
    required this.idUser,
    required this.file,
    required this.diagnosa,
    required this.keakuratan,
    required this.deskripsi,
    required this.createdAt,
    required this.updatedAt,
  });

  static int _asInt(dynamic value, [int fallback = 0]) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? fallback;
    return fallback;
  }

  static DateTime _asDateTime(dynamic value) {
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value) ?? DateTime.now();
    }
    return DateTime.now();
  }

  factory DataPredict.fromJson(Map<String, dynamic> json) {
    return DataPredict(
      id: _asInt(json['id']),
      idUser: _asInt(json['id_user']),
      file: json['file']?.toString() ?? '',
      diagnosa: json['diagnosa']?.toString() ?? '',
      keakuratan: json['keakuratan']?.toString() ?? '0',
      deskripsi: json['deskripsi']?.toString(),
      createdAt: _asDateTime(json['created_at']),
      updatedAt: _asDateTime(json['updated_at']),
    );
  }

  @override
  String toString() {
    return 'DataPredict(id: $id, idUser: $idUser, file: $file, diagnosa: $diagnosa, keakuratan: $keakuratan, deskripsi: $deskripsi, createdAt: $createdAt, updatedAt: $updatedAt)';
  }
}

class SuccessResponsePredict {
  final String status;
  final DataPredict data;

  SuccessResponsePredict({required this.status, required this.data});

  factory SuccessResponsePredict.fromJson(Map<String, dynamic> json) {
    return SuccessResponsePredict(
      status: json['status'],
      data: DataPredict.fromJson(json['data']),
    );
  }
}

class SuccessListResponsePredict {
  final String status;
  final List<DataPredict> data;

  SuccessListResponsePredict({required this.status, required this.data});

  factory SuccessListResponsePredict.fromJson(Map<String, dynamic> json) {
    return SuccessListResponsePredict(
      status: json['status'],
      data: (json['data'] as List).map((e) => DataPredict.fromJson(e)).toList(),
    );
  }
}
