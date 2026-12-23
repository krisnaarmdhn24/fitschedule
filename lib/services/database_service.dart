
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/latihan.dart';

class DatabaseService {
  static const String _tabel = 'latihan';
  Database? _db;

  Future<Database> get database async {
    if (_db != null && _db!.isOpen) return _db!;

    try {
      _db = await openDatabase(
        join(await getDatabasesPath(), 'fitschedule.db'),
        version: 1,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE $_tabel (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              nama TEXT NOT NULL,
              kategori TEXT NOT NULL,
              jumlah_set INTEGER NOT NULL,
              repetisi INTEGER NOT NULL,
              beban REAL NOT NULL,
              tanggal TEXT NOT NULL,
              catatan TEXT,
              selesai INTEGER NOT NULL DEFAULT 0
            )
          ''');
        },
      );
      return _db!;
    } catch (e) {
      debugPrint('Gagal membuka database: $e');
      rethrow;
    }
  }

  Future<List<Latihan>> ambilSemua() async {
    try {
      final db = await database;
      final hasil = await db.query(
        _tabel,
        orderBy: 'tanggal ASC, id ASC',
      );
      return hasil.map(Latihan.fromMap).toList();
    } catch (e) {
      debugPrint('Gagal mengambil data latihan: $e');
      rethrow;
    }
  }

  Future<void> tambah(Latihan latihan) async {
    try {
      final db = await database;
      await db.insert(_tabel, latihan.toMap());
    } catch (e) {
      debugPrint('Gagal menambahkan latihan: $e');
      rethrow;
    }
  }

  Future<void> ubah(Latihan latihan) async {
    try {
      final db = await database;
      await db.update(
        _tabel,
        latihan.toMap(),
        where: 'id = ?',
        whereArgs: [latihan.id],
      );
    } catch (e) {
      debugPrint('Gagal mengubah latihan: $e');
      rethrow;
    }
  }

  Future<void> hapus(int id) async {
    try {
      final db = await database;
      await db.delete(
        _tabel,
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      debugPrint('Gagal menghapus latihan: $e');
      rethrow;
    }
  }
}
