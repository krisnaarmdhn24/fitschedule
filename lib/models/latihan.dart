const List<String> daftarKategori = [
  'Dada',
  'Punggung',
  'Kaki',
  'Bahu',
  'Lengan',
  'Perut',
];

class Latihan {
  final int? id;
  final String nama;
  final String kategori;
  final int jumlahSet;
  final int repetisi;
  final double beban; // dalam kilogram
  final DateTime tanggal;
  final String catatan;
  final bool selesai;

  const Latihan({
    this.id,
    required this.nama,
    required this.kategori,
    required this.jumlahSet,
    required this.repetisi,
    required this.beban,
    required this.tanggal,
    this.catatan = '',
    this.selesai = false,
  });

  // Salinan data dengan status selesai yang baru.
  Latihan denganStatus(bool status) {
    return Latihan.fromMap({...toMap(), 'selesai': status ? 1 : 0});
  }

  // Volume latihan = set x repetisi x beban.
  double get volume => jumlahSet * repetisi * beban;

  String get tanggalTampil {
    final hari = tanggal.day.toString().padLeft(2, '0');
    final bulan = tanggal.month.toString().padLeft(2, '0');
    return '$hari/$bulan/${tanggal.year}';
  }

  // Objek -> Map untuk disimpan ke SQLite.
  // Nama kolom "jumlah_set" dipakai karena SET adalah kata kunci SQL.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama': nama,
      'kategori': kategori,
      'jumlah_set': jumlahSet,
      'repetisi': repetisi,
      'beban': beban,
      'tanggal': tanggal.toIso8601String(),
      'catatan': catatan,
      'selesai': selesai ? 1 : 0, // SQLite tidak punya tipe bool
    };
  }

  // Map dari SQLite -> objek.
  factory Latihan.fromMap(Map<String, dynamic> map) {
    return Latihan(
      id: map['id'] as int?,
      nama: map['nama'] as String,
      kategori: map['kategori'] as String,
      jumlahSet: map['jumlah_set'] as int,
      repetisi: map['repetisi'] as int,
      beban: (map['beban'] as num).toDouble(),
      tanggal: DateTime.parse(map['tanggal'] as String),
      catatan: map['catatan'] as String? ?? '',
      selesai: map['selesai'] == 1,
    );
  }
}