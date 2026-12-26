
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

  Latihan? cariById(int id) {
    for (final item in _semua) {
      if (item.id == id) return item;
    }

    return null;
  }

  void cari(String kataKunci) {
    _kataKunci = kataKunci;
    notifyListeners();
  }

  void pilihKategori(String? kategori) {
    filterKategori = kategori;
    notifyListeners();
  }

  void ubahUrutan(String nilai) {
    _urutan = nilai;
    notifyListeners();
  }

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
