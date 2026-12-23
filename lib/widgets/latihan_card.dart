import 'package:flutter/material.dart';

import '../models/latihan.dart';

class LatihanCard extends StatelessWidget {
  const LatihanCard({
    super.key,
    required this.latihan,
    required this.onTap,
    required this.onStatus,
  });

  final Latihan latihan;
  final VoidCallback onTap;
  final ValueChanged<bool> onStatus;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        leading: Checkbox(
          value: latihan.selesai,
          onChanged: (nilai) => onStatus(nilai ?? false),
        ),
        title: Text(latihan.nama),
        subtitle: Text(
          '${latihan.kategori} • ${latihan.jumlahSet} x ${latihan.repetisi} '
          '• ${latihan.beban} kg\n${latihan.tanggalTampil}',
        ),
        isThreeLine: true,
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}