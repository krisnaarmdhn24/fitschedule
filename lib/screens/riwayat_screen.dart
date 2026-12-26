
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/latihan_provider.dart';
import '../widgets/latihan_card.dart';
import '../widgets/state_views.dart';
import 'detail_screen.dart';

class RiwayatScreen extends StatelessWidget {
  const RiwayatScreen({super.key});

  void _bukaDetail(BuildContext context, int id) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailScreen(latihanId: id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LatihanProvider>();
    final daftar = provider.daftarRiwayatSelesai;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Riwayat Latihan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: _isi(context, provider, daftar),
    );
  }

  Widget _isi(
    BuildContext context,
    LatihanProvider provider,
    List daftar,
  ) {
    if (provider.sedangMemuat) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (provider.pesanError != null) {
      return PesanTengah(
        ikon: Icons.error_outline,
        pesan: provider.pesanError!,
        onCobaLagi: provider.muatData,
      );
    }

    if (daftar.isEmpty) {
      return const PesanTengah(
        ikon: Icons.history_rounded,
        pesan: 'Belum ada latihan yang diselesaikan.',
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Card(
            child: ListTile(
              leading: const CircleAvatar(
                child: Icon(Icons.check_circle_outline),
              ),
              title: const Text('Total latihan selesai'),
              trailing: Text(
                '${daftar.length}',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
            itemCount: daftar.length,
            itemBuilder: (context, index) {
              final latihan = daftar[index];

              return LatihanCard(
                latihan: latihan,
                onStatus: (status) async {
                  final berhasil = await provider.simpan(
                    latihan.denganStatus(status),
                  );

                  if (!context.mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        berhasil
                            ? 'Status latihan diperbarui'
                            : 'Gagal memperbarui status',
                      ),
                    ),
                  );
                },
                onTap: () {
                  _bukaDetail(context, latihan.id!);
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
