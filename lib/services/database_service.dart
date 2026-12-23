import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/latihan.dart';

class DatabaseService {
  static const String _tabel = 'latihan';
  Database? _db;

  // Database dibuka sekali saja, lalu dipakai ulang.
  Future<Database> get database async {
    return _db ??= await openDatabase(
      join(await getDatabasesPath(), 'fitschedule.db'),
      version: 1,
      onCreate: (db, version) {
        return db.execute('''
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
  }

  Future<List<Latihan>> ambilSemua() async {
    final db = await database;
    final hasil = await db.query(_tabel, orderBy: 'tanggal ASC, id ASC');
    return hasil.map(Latihan.fromMap).toList();
  }

  Future<void> tambah(Latihan latihan) async {
    final db = await database;
    await db.insert(_tabel, latihan.toMap());
  }

  Future<void> ubah(Latihan latihan) async {
    final db = await database;
    await db.update(
      _tabel,
      latihan.toMap(),
      where: 'id = ?',
      whereArgs: [latihan.id],
    );
  }

  Future<void> hapus(int id) async {
    final db = await database;
    await db.delete(_tabel, where: 'id = ?', whereArgs: [id]);
  }
}