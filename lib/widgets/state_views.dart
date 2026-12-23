import 'package:flutter/material.dart';

// Tampilan untuk keadaan kosong dan galat.
class PesanTengah extends StatelessWidget {
  const PesanTengah({
    super.key,
    required this.ikon,
    required this.pesan,
    this.onCobaLagi,
  });

  final IconData ikon;
  final String pesan;
  final VoidCallback? onCobaLagi;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(ikon, size: 64, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 12),
            Text(pesan, textAlign: TextAlign.center),
            if (onCobaLagi != null) ...[
              const SizedBox(height: 12),
              FilledButton(
                onPressed: onCobaLagi,
                child: const Text('Coba lagi'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}