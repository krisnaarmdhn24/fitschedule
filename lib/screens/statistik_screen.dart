import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/latihan_provider.dart';
import '../widgets/state_views.dart';

class StatistikScreen extends StatelessWidget {
  const StatistikScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LatihanProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Statistik')),
      body: _isi(provider),
    );
  }

  Widget _isi(LatihanProvider provider) {
    if (provider.sedangMemuat) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.pesanError != null) {
      return PesanTengah(
        ikon: Icons.error_outline,
        pesan: provider.pesanError!,
        onCobaLagi: provider.muatData,
      );
    }
    if (provider.dataKosong) {
      return const PesanTengah(
        ikon: Icons.bar_chart,
        pesan: 'Belum ada data untuk ditampilkan.',
      );
    }

    final data = provider.volumePerKategori;
    // Nilai terbesar dipakai sebagai panjang grafik 100%.
    final terbesar = data.values.fold(0.0, max);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: ListTile(
            title: const Text('Latihan selesai'),
            trailing: Text('${provider.totalSelesai} / ${provider.totalLatihan}'),
          ),
        ),
        Card(
          child: ListTile(
            title: const Text('Total volume'),
            trailing: Text('${provider.totalVolume.toStringAsFixed(1)} kg'),
          ),
        ),
        const SizedBox(height: 16),
        const Text('Volume per kategori otot'),
        for (final item in data.entries) ...[
          const SizedBox(height: 12),
          Text('${item.key}: ${item.value.toStringAsFixed(1)} kg'),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: terbesar == 0 ? 0 : item.value / terbesar,
            minHeight: 12,
          ),
        ],
      ],
    );
  }
}