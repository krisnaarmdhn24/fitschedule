
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/latihan.dart';
import '../providers/latihan_provider.dart';
import '../widgets/latihan_card.dart';
import '../widgets/state_views.dart';
import 'detail_screen.dart';
import 'form_screen.dart';
import 'statistik_screen.dart';
import 'weekly_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _buka(BuildContext context, Widget halaman) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => halaman),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LatihanProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'FitSchedule',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Statistik latihan',
            icon: const Icon(Icons.bar_chart_rounded),
            onPressed: () {
              _buka(context, const StatistikScreen());
            },
          ),
          IconButton(
            tooltip: 'Jadwal mingguan',
            icon: const Icon(Icons.calendar_month_rounded),
            onPressed: () {
              _buka(context, const WeeklyScreen());
            },
          ),
        ],
      ),

      body: Column(
        children: [
          // Pencarian latihan
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: provider.cari,
              decoration: InputDecoration(
                hintText: 'Cari nama latihan...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  tooltip: 'Hapus pencarian',
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    provider.cari('');
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),

          // Filter kategori
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final kategori in [null, ...daftarKategori])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(kategori ?? 'Semua'),
                      selected:
                          provider.filterKategori == kategori,
                      onSelected: (_) {
                        provider.pilihKategori(kategori);
                      },
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Daftar latihan
          Expanded(
            child: _isi(context, provider),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          _buka(context, const FormScreen());
        },
        icon: const Icon(Icons.add),
        label: const Text('Tambah Latihan'),
      ),
    );
  }

  Widget _isi(
    BuildContext context,
    LatihanProvider provider,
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

    final daftar = provider.daftarTampil;

    if (daftar.isEmpty) {
      return PesanTengah(
        ikon: Icons.fitness_center,
        pesan: provider.dataKosong
            ? 'Belum ada jadwal latihan. Tekan tombol Tambah Latihan.'
            : 'Latihan tidak ditemukan.',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(
        left: 12,
        right: 12,
        bottom: 100,
        top: 8,
      ),
      itemCount: daftar.length,
      itemBuilder: (context, index) {
        final latihan = daftar[index];

        return LatihanCard(
          latihan: latihan,
          onStatus: (status) async {
            final messenger = ScaffoldMessenger.of(context);

            final berhasil = await provider.simpan(
              latihan.denganStatus(status),
            );

            if (!context.mounted) return;

            messenger.showSnackBar(
              SnackBar(
                content: Text(
                  berhasil
                      ? 'Status latihan berhasil diperbarui'
                      : 'Gagal mengubah status latihan',
                ),
              ),
            );
          },
          onTap: () {
            _buka(
              context,
              DetailScreen(latihanId: latihan.id!),
            );
          },
        );
      },
    );
  }
}
