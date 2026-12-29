import 'package:flutter/material.dart';

/// Ana ekrandaki şarj, RAM ve CPU kartları.
class MetrikKarti extends StatelessWidget {
  const MetrikKarti({
    super.key,
    required this.ikon,
    required this.baslik,
    required this.deger,
    required this.oran,
    required this.renk,
    required this.detaylar,
  });

  final IconData ikon;
  final String baslik;
  final String deger;
  final double oran; // 0 ile 1 arası
  final Color renk;
  final Map<String, String> detaylar;

  @override
  Widget build(BuildContext context) {
    final yazi = Theme.of(context).textTheme;
    final soluk = Theme.of(context).colorScheme.onSurfaceVariant;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(ikon, color: renk),
                const SizedBox(width: 8),
                Expanded(child: Text(baslik, style: yazi.titleMedium)),
                Text(deger, style: yazi.headlineSmall),
              ],
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: oran.clamp(0.0, 1.0).toDouble(),
              color: renk,
              backgroundColor: renk.withAlpha(45),
              minHeight: 8,
            ),
            const SizedBox(height: 12),
            for (final d in detaylar.entries)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(d.key,
                          style: yazi.bodyMedium?.copyWith(color: soluk)),
                    ),
                    Text(d.value, style: yazi.bodyMedium),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
