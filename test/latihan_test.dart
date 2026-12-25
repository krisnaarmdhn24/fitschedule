import 'package:flutter_test/flutter_test.dart';
import 'package:fitschedule/models/latihan.dart';

void main() {
  final latihan = Latihan(
    id: 1,
    nama: 'Bench Press',
    kategori: 'Dada',
    jumlahSet: 3,
    repetisi: 10,
    beban: 40,
    tanggal: DateTime(2026, 12, 1),
  );

  test('volume = set x repetisi x beban', () {
    expect(latihan.volume, 1200);
  });

  test('toMap lalu fromMap menghasilkan data yang sama', () {
    final hasil = Latihan.fromMap(latihan.toMap());
    expect(hasil.nama, latihan.nama);
    expect(hasil.jumlahSet, latihan.jumlahSet);
    expect(hasil.beban, latihan.beban);
    expect(hasil.tanggal, latihan.tanggal);
  });
}