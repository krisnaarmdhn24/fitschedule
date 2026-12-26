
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
import 'riwayat_screen.dart';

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

    final total = provider.totalLatihan;
    final selesai = provider.totalSelesai;
    final belum = total - selesai;
    final progres = total == 0 ? 0.0 : selesai / total;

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
          IconButton(
            tooltip: 'Riwayat latihan',
            icon: const Icon(Icons.history_rounded),
            onPressed: () {
              _buka(context, const RiwayatScreen());
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: provider.cari,
              decoration: InputDecoration(
                hintText: 'Cari nama latihan...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),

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
                      selected: provider.filterKategori == kategori,
                      onSelected: (_) {
                        provider.pilihKategori(kategori);
                      },
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                const Icon(Icons.sort),
                const SizedBox(width: 8),
                const Text(
                  'Urutkan:',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButton<String>(
                    value: provider.urutan,
                    isExpanded: true,
                    underline: const SizedBox(),
                    items: const [
                      DropdownMenuItem(
                        value: 'Terbaru',
                        child: Text('Tanggal terbaru'),
                      ),
                      DropdownMenuItem(
                        value: 'Terlama',
                        child: Text('Tanggal terlama'),
                      ),
                      DropdownMenuItem(
                        value: 'Nama A-Z',
                        child: Text('Nama A-Z'),
                      ),
                      DropdownMenuItem(
                        value: 'Nama Z-A',
                        child: Text('Nama Z-A'),
                      ),
                    ],
                    onChanged: (nilai) {
                      if (nilai != null) {
                        provider.ubahUrutan(nilai);
                      }
                    },
                  ),
                ),
              ],
            ),
          ),

          // PROGRES LATIHAN
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Progres Latihan',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _itemProgres(
                          'Total',
                          total.toString(),
                          Icons.fitness_center,
                        ),
                        _itemProgres(
                          'Selesai',
                          selesai.toString(),
                          Icons.check_circle_outline,
                        ),
                        _itemProgres(
                          'Belum',
                          belum.toString(),
                          Icons.pending_actions,
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    LinearProgressIndicator(
                      value: progres,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      total == 0
                          ? 'Belum ada progres latihan'
                          : '${(progres * 100).toStringAsFixed(0)}% latihan selesai',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const Divider(height: 24),
                    Row(
                      children: [
                        const Icon(Icons.monitor_weight_outlined),
                        const SizedBox(width: 8),
                        const Text('Total volume latihan'),
                        const Spacer(),
                        Text(
                          provider.totalVolume.toStringAsFixed(1),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // TARGET LATIHAN MINGGUAN
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.flag_rounded),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'Target Latihan Mingguan',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Text(
                          '${provider.latihanSelesaiMingguIni}/${provider.targetMingguan}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    LinearProgressIndicator(
                      value: provider.progresMingguan,
                      minHeight: 9,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      provider.targetMingguanTercapai
                          ? 'Target mingguan berhasil tercapai!'
                          : 'Sisa ${provider.sisaTargetMingguan} latihan untuk mencapai target.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 4),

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

  Widget _itemProgres(
    String judul,
    String nilai,
    IconData ikon,
  ) {
    return Column(
      children: [
        Icon(ikon, size: 24),
        const SizedBox(height: 5),
        Text(
          nilai,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(judul),
      ],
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
            // KONFIRMASI PENYELESAIAN LATIHAN.
            if (status) {
              final konfirmasi = await showDialog<bool>(
                context: context,
                builder: (dialogContext) {
                  return AlertDialog(
                    title: const Text('Konfirmasi Latihan'),
                    content: const Text(
                      'Apakah kamu yakin latihan ini sudah selesai?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.pop(dialogContext, false);
                        },
                        child: const Text('Batal'),
                      ),
                      FilledButton(
                        onPressed: () {
                          Navigator.pop(dialogContext, true);
                        },
                        child: const Text('Ya, Selesai'),
                      ),
                    ],
                  );
                },
              );

              // CEK CONTEXT SETELAH DIALOG.
              if (!context.mounted) return;

              if (konfirmasi != true) return;
            }

            final messenger = ScaffoldMessenger.of(context);

            final berhasil = await provider.simpan(
              latihan.denganStatus(status),
            );

            // CEK CONTEXT SETELAH PROSES SIMPAN.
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
