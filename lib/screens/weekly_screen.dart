
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';


import '../providers/latihan_provider.dart';
import 'detail_screen.dart';

class WeeklyScreen extends StatefulWidget {
  const WeeklyScreen({super.key});

  @override
  State<WeeklyScreen> createState() => _WeeklyScreenState();
}

class _WeeklyScreenState extends State<WeeklyScreen> {
  int _offsetMinggu = 0;

  static const List<String> _namaHari = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  static const List<String> _namaBulan = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  DateTime get _awalMinggu {
    final sekarang = DateUtils.dateOnly(DateTime.now());
    final senin = sekarang.subtract(
      Duration(days: sekarang.weekday - 1),
    );

    return senin.add(Duration(days: _offsetMinggu * 7));
  }

  String _formatRentang(DateTime awal, DateTime akhir) {
    if (awal.month == akhir.month &&
        awal.year == akhir.year) {
      return '${awal.day}–${akhir.day} '
          '${namaBulan[awal.month - 1]} ${awal.year}';
    }

    return '${awal.day} ${namaBulan[awal.month - 1]} – '
        '${akhir.day} ${namaBulan[akhir.month - 1]} ${akhir.year}';
  }

  String get namaBulan {
    return _namaBulan[_awalMinggu.month - 1];
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LatihanProvider>();
    final awal = _awalMinggu;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Jadwal Mingguan'),
        actions: [
          IconButton(
            tooltip: 'Minggu ini',
            onPressed: () {
              setState(() => _offsetMinggu = 0);
            },
            icon: const Icon(Icons.today),
          ),
        ],
      ),
      body: Column(
        children: [
          _navigasiMinggu(awal),
          Expanded(
            child: provider.sedangMemuat
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : provider.pesanError != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.error_outline,
                                size: 42,
                              ),
                              const SizedBox(height: 8),
                              Text(provider.pesanError!),
                              TextButton(
                                onPressed: provider.muatData,
                                child: const Text('Coba lagi'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : _daftarHari(provider, awal),
          ),
        ],
      ),
    );
  }

  Widget _navigasiMinggu(DateTime awal) {
    final akhir = awal.add(const Duration(days: 6));

    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 8,
          vertical: 12,
        ),
        child: Row(
          children: [
            IconButton(
              tooltip: 'Minggu sebelumnya',
              onPressed: () {
                setState(() => _offsetMinggu--);
              },
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Column(
                children: [
                  Text(
                    _formatRentang(awal, akhir),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _offsetMinggu == 0
                        ? 'Minggu ini'
                        : _offsetMinggu < 0
                            ? 'Minggu sebelumnya'
                            : 'Minggu berikutnya',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Minggu berikutnya',
              onPressed: () {
                setState(() => _offsetMinggu++);
              },
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
      ),
    );
  }

  Widget _daftarHari(
    LatihanProvider provider,
    DateTime awal,
  ) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 20),
      itemCount: 7,
      itemBuilder: (context, index) {
        final tanggal = awal.add(Duration(days: index));

        final latihanHari = provider.daftarTampil.where((latihan) {
          return DateUtils.isSameDay(latihan.tanggal, tanggal);
        }).toList();

        final hariIni = DateUtils.isSameDay(
          tanggal,
          DateTime.now(),
        );

        final jumlahSelesai =
            latihanHari.where((item) => item.selesai).length;

        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                color: hariIni
                    ? Theme.of(context).colorScheme.primaryContainer
                    : Theme.of(context).colorScheme.surfaceContainerHighest,
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${_namaHari[index]}, '
                        '${tanggal.day} '
                        '${_namaBulan[tanggal.month - 1]}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (hariIni)
                      const Chip(
                        label: Text('Hari ini'),
                        visualDensity: VisualDensity.compact,
                      ),
                    Text(
                      '${latihanHari.length} latihan',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              if (latihanHari.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Icon(Icons.event_busy, size: 20),
                      SizedBox(width: 8),
                      Text('Tidak ada jadwal latihan'),
                    ],
                  ),
                )
              else ...[
                for (final latihan in latihanHari)
                  ListTile(
                    leading: CircleAvatar(
                      child: Icon(
                        latihan.selesai
                            ? Icons.check
                            : Icons.fitness_center,
                      ),
                    ),
                    title: Text(latihan.nama),
                    subtitle: Text(
                      '${latihan.kategori} • '
                      '${latihan.jumlahSet} set × '
                      '${latihan.repetisi} repetisi',
                    ),
                    trailing: Icon(
                      latihan.selesai
                          ? Icons.check_circle
                          : Icons.chevron_right,
                      color: latihan.selesai
                          ? Colors.green
                          : null,
                    ),
                    onTap: latihan.id == null
                        ? null
                        : () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DetailScreen(
                                  latihanId: latihan.id!,
                                ),
                              ),
                            );
                          },
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Text(
                    '$jumlahSelesai dari ${latihanHari.length} latihan selesai',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
