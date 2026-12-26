
import 'package:flutter/foundation.dart';

import '../models/latihan.dart';
import '../services/database_service.dart';

class LatihanProvider extends ChangeNotifier {
  LatihanProvider(this._service);

  final DatabaseService _service;

  List<Latihan> _semua = [];
  bool sedangMemuat = false;
  String? pesanError;
  String _kataKunci = '';
  String? filterKategori;

  String _urutan = 'Terbaru';

  String get urutan => _urutan;

  bool get dataKosong => _semua.isEmpty;

  // Daftar latihan yang sudah difilter dan diurutkan.
  List<Latihan> get daftarTampil {
    final hasil = _semua.where((item) {
      final cocokNama =
          item.nama.toLowerCase().contains(_kataKunci.toLowerCase());

      final cocokKategori =
          filterKategori == null || item.kategori == filterKategori;

      return cocokNama && cocokKategori;
    }).toList();

    switch (_urutan) {
      case 'Terlama':
        hasil.sort((a, b) => a.tanggal.compareTo(b.tanggal));
        break;
      case 'Nama A-Z':
        hasil.sort(
          (a, b) => a.nama.toLowerCase().compareTo(b.nama.toLowerCase()),
        );
        break;
      case 'Nama Z-A':
        hasil.sort(
          (a, b) => b.nama.toLowerCase().compareTo(a.nama.toLowerCase()),
        );
        break;
      default:
        hasil.sort((a, b) => b.tanggal.compareTo(a.tanggal));
    }

    return hasil;
  }

  // Riwayat latihan yang sudah selesai.
  List<Latihan> get daftarRiwayatSelesai {
    final hasil = _semua.where((item) => item.selesai).toList();

    hasil.sort((a, b) => b.tanggal.compareTo(a.tanggal));

    return hasil;
  }

  // Statistik latihan.
  int get totalLatihan => _semua.length;

  int get totalSelesai =>
      _semua.where((item) => item.selesai).length;

  double get totalVolume => _semua
      .where((item) => item.selesai)
      .fold(0, (total, item) => total + item.volume);

  Map<String, double> get volumePerKategori {
    final hasil = <String, double>{};

    for (final item in _semua.where((item) => item.selesai)) {
      hasil[item.kategori] =
          (hasil[item.kategori] ?? 0) + item.volume;
    }

    return hasil;
  }

  // TARGET LATIHAN MINGGUAN.
  int get targetMingguan => 3;

  // Menghitung latihan selesai dari Senin sampai Minggu.
  int get latihanSelesaiMingguIni {
    final sekarang = DateTime.now();

    final awalMinggu = DateTime(
      sekarang.year,
      sekarang.month,
      sekarang.day,
    ).subtract(Duration(days: sekarang.weekday - 1));

    final akhirMinggu = awalMinggu.add(
      const Duration(days: 7),
    );

    return _semua.where((item) {
      return item.selesai &&
          !item.tanggal.isBefore(awalMinggu) &&
          item.tanggal.isBefore(akhirMinggu);
    }).length;
  }

  // Menghitung sisa target latihan.
  int get sisaTargetMingguan {
    final sisa = targetMingguan - latihanSelesaiMingguIni;
    return sisa > 0 ? sisa : 0;
  }

  // Menghitung persentase progres mingguan.
  double get progresMingguan {
    return (latihanSelesaiMingguIni / targetMingguan)
        .clamp(0.0, 1.0)
        .toDouble();
  }

  // Memeriksa apakah target sudah tercapai.
  bool get targetMingguanTercapai {
    return latihanSelesaiMingguIni >= targetMingguan;
  }

  // Mencari latihan berdasarkan ID.
  Latihan? cariById(int id) {
    for (final item in _semua) {
      if (item.id == id) return item;
    }

    return null;
  }

  // Pencarian latihan.
  void cari(String kataKunci) {
    _kataKunci = kataKunci;
    notifyListeners();
  }

  // Filter kategori.
  void pilihKategori(String? kategori) {
    filterKategori = kategori;
    notifyListeners();
  }

  // Mengubah urutan latihan.
  void ubahUrutan(String nilai) {
    _urutan = nilai;
    notifyListeners();
  }

  // Memuat data dari database.
  Future<void> muatData() async {
    sedangMemuat = true;
    pesanError = null;
    notifyListeners();

    try {
      _semua = await _service.ambilSemua();
    } catch (e) {
      pesanError = 'Gagal memuat data: $e';
    }

    sedangMemuat = false;
    notifyListeners();
  }

  // Menambah atau mengubah latihan.
  Future<bool> simpan(Latihan latihan) async {
    try {
      if (latihan.id == null) {
        await _service.tambah(latihan);
      } else {
        await _service.ubah(latihan);
      }

      await muatData();
      return true;
    } catch (e) {
      debugPrint('Gagal menyimpan: $e');
      return false;
    }
  }

  // Menghapus latihan.
  Future<bool> hapus(int id) async {
    try {
      await _service.hapus(id);
      await muatData();
      return true;
    } catch (e) {
      debugPrint('Gagal menghapus: $e');
      return false;
    }
  }
}
