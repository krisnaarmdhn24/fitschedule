import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/latihan.dart';
import '../providers/latihan_provider.dart';

class FormScreen extends StatefulWidget {
  const FormScreen({super.key, this.latihan});

  // null = tambah data baru, ada isinya = ubah data.
  final Latihan? latihan;

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nama;
  late final TextEditingController _set;
  late final TextEditingController _repetisi;
  late final TextEditingController _beban;
  late final TextEditingController _catatan;
  late String _kategori;
  late DateTime _tanggal;
  bool _menyimpan = false;

  @override
  void initState() {
    super.initState();
    final data = widget.latihan;
    _nama = TextEditingController(text: data?.nama ?? '');
    _set = TextEditingController(text: data?.jumlahSet.toString() ?? '');
    _repetisi = TextEditingController(text: data?.repetisi.toString() ?? '');
    _beban = TextEditingController(text: data?.beban.toString() ?? '');
    _catatan = TextEditingController(text: data?.catatan ?? '');
    _kategori = data?.kategori ?? daftarKategori.first;
    _tanggal = data?.tanggal ?? DateTime.now();
  }

  @override
  void dispose() {
    _nama.dispose();
    _set.dispose();
    _repetisi.dispose();
    _beban.dispose();
    _catatan.dispose();
    super.dispose();
  }

  String? _validasiBulat(String? nilai) {
    final angka = int.tryParse(nilai?.trim() ?? '');
    if (angka == null || angka <= 0 || angka > 1000) {
      return 'Isi angka bulat 1 - 1000';
    }
    return null;
  }

  // Menerima koma maupun titik desimal. Beban 0 = tanpa alat.
  double? _bacaBeban(String? nilai) {
    return double.tryParse((nilai ?? '').trim().replaceAll(',', '.'));
  }

  Future<void> _pilihTanggal() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (hasil != null && mounted) {
      setState(() => _tanggal = hasil);
    }
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() => _menyimpan = true);

    final latihan = Latihan(
      id: widget.latihan?.id,
      nama: _nama.text.trim(),
      kategori: _kategori,
      jumlahSet: int.parse(_set.text.trim()),
      repetisi: int.parse(_repetisi.text.trim()),
      beban: _bacaBeban(_beban.text)!,
      tanggal: _tanggal,
      catatan: _catatan.text.trim(),
      selesai: widget.latihan?.selesai ?? false,
    );
    final berhasil = await context.read<LatihanProvider>().simpan(latihan);

    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(berhasil ? 'Latihan disimpan' : 'Gagal menyimpan'),
      ),
    );
    if (berhasil) {
      Navigator.pop(context);
    } else {
      setState(() => _menyimpan = false);
    }
  }

  InputDecoration _dekorasi(String label) {
    return InputDecoration(
      labelText: label,
      border: const OutlineInputBorder(),
    );
  }

  @override
  Widget build(BuildContext context) {
    const jarak = SizedBox(height: 12);
    final labelTanggal =
        '${_tanggal.day}/${_tanggal.month}/${_tanggal.year}';

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.latihan == null ? 'Tambah Latihan' : 'Ubah Latihan'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nama,
                decoration: _dekorasi('Nama latihan'),
                validator: (nilai) => (nilai ?? '').trim().length < 3
                    ? 'Nama minimal 3 huruf'
                    : null,
              ),
              jarak,
              DropdownButtonFormField<String>(
                initialValue: _kategori,
                decoration: _dekorasi('Kategori otot'),
                items: [
                  for (final k in daftarKategori)
                    DropdownMenuItem(value: k, child: Text(k)),
                ],
                onChanged: (nilai) => _kategori = nilai!,
              ),
              jarak,
              TextFormField(
                controller: _set,
                decoration: _dekorasi('Jumlah set'),
                keyboardType: TextInputType.number,
                validator: _validasiBulat,
              ),
              jarak,
              TextFormField(
                controller: _repetisi,
                decoration: _dekorasi('Repetisi per set'),
                keyboardType: TextInputType.number,
                validator: _validasiBulat,
              ),
              jarak,
              TextFormField(
                controller: _beban,
                decoration: _dekorasi('Beban (kg)'),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                validator: (nilai) {
                  final angka = _bacaBeban(nilai);
                  if (angka == null || !(angka >= 0 && angka <= 1000)) {
                    return 'Isi beban 0 - 1000';
                  }
                  return null;
                },
              ),
              jarak,
              OutlinedButton.icon(
                onPressed: _pilihTanggal,
                icon: const Icon(Icons.calendar_today),
                label: Text('Tanggal: $labelTanggal'),
              ),
              jarak,
              TextFormField(
                controller: _catatan,
                decoration: _dekorasi('Catatan (opsional)'),
                maxLines: 3,
              ),
              jarak,
              FilledButton(
                onPressed: _menyimpan ? null : _simpan,
                child: Text(_menyimpan ? 'Menyimpan...' : 'Simpan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}