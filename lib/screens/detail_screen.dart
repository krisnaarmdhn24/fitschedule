import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/latihan_provider.dart';
import '../widgets/state_views.dart';
import 'form_screen.dart';

class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key, required this.latihanId});

  final int latihanId;

  Future<void> _konfirmasiHapus(BuildContext context) async {
    final provider = context.read<LatihanProvider>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final yakin = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus latihan?'),
        content: const Text('Data yang dihapus tidak bisa dikembalikan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (yakin != true) {
      return;
    }

    final berhasil = await provider.hapus(latihanId);
    if (berhasil) {
      navigator.pop();
    }
    messenger.showSnackBar(
      SnackBar(
        content: Text(berhasil ? 'Latihan dihapus' : 'Gagal menghapus'),
      ),
    );
  }

  Widget _baris(String label, String nilai) {
    return ListTile(title: Text(label), subtitle: Text(nilai));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LatihanProvider>();
    final latihan = provider.cariById(latihanId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Latihan'),
        actions: latihan == null
            ? null
            : [
                IconButton(
                  tooltip: 'Ubah',
                  icon: const Icon(Icons.edit),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FormScreen(latihan: latihan),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Hapus',
                  icon: const Icon(Icons.delete),
                  onPressed: () => _konfirmasiHapus(context),
                ),
              ],
      ),
      body: provider.sedangMemuat
          ? const Center(child: CircularProgressIndicator())
          : latihan == null
              ? const PesanTengah(
                  ikon: Icons.search_off,
                  pesan: 'Data tidak tersedia.',
                )
              : ListView(
                  children: [
                    _baris('Nama latihan', latihan.nama),
                    _baris('Kategori otot', latihan.kategori),
                    _baris('Set x Repetisi',
                        '${latihan.jumlahSet} x ${latihan.repetisi}'),
                    _baris('Beban', '${latihan.beban} kg'),
                    _baris('Total volume', '${latihan.volume} kg'),
                    _baris('Tanggal', latihan.tanggalTampil),
                    _baris('Status', latihan.selesai ? 'Selesai' : 'Belum'),
                    _baris(
                      'Catatan',
                      latihan.catatan.isEmpty ? '-' : latihan.catatan,
                    ),
                  ],
                ),
    );
  }
}