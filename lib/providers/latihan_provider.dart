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

  bool get dataKosong => _semua.isEmpty;

  // Daftar yang sudah disaring oleh pencarian dan filter kategori.
  List<Latihan> get daftarTampil {
    return _semua.where((item) {
      final cocokNama =
          item.nama.toLowerCase().contains(_kataKunci.toLowerCase());
      final cocokKategori =
          filterKategori == null || item.kategori == filterKategori;
      return cocokNama && cocokKategori;
    }).toList();
  }

  int get totalLatihan => _semua.length;

  int get totalSelesai => _semua.where((item) => item.selesai).length;

  // Volume hanya dihitung dari latihan yang sudah selesai.
  double get totalVolume => _semua
      .where((item) => item.selesai)
      .fold(0, (total, item) => total + item.volume);

  Map<String, double> get volumePerKategori {
    final hasil = <String, double>{};
    for (final item in _semua.where((item) => item.selesai)) {
      hasil[item.kategori] = (hasil[item.kategori] ?? 0) + item.volume;
    }
    return hasil;
  }

  Latihan? cariById(int id) {
    for (final item in _semua) {
      if (item.id == id) {
        return item;
      }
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

  // Mengembalikan true jika berhasil, false jika gagal.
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