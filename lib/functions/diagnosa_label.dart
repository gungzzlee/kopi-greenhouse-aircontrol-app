/// Label tampilan untuk kelas hasil model klasifikasi daun kopi.
///
/// Kelas dari server (model MobileNetV2 4 kelas): `miner`, `nodisease`,
/// `phoma`, `rust`, ditambah `NotFound` jika keyakinan model di bawah ambang.
const Map<String, String> _diagnosaLabels = {
  'miner': 'Leaf Miner',
  'nodisease': 'Sehat',
  'phoma': 'Phoma',
  'rust': 'Karat Daun (Rust)',
  'notfound': 'Tidak Dikenali',
};

String diagnosaLabel(String raw) {
  final key = raw.trim().toLowerCase();
  if (key.isEmpty) return '-';
  final known = _diagnosaLabels[key];
  if (known != null) return known;

  // Kelas yang belum dikenal: tampilkan dalam Title Case
  return key
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');
}
