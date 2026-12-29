import 'package:flutter/material.dart';

import '../models/uyari.dart';
import '../services/takip_yoneticisi.dart';
import '../widgets/cizgi_grafik.dart' show saatYaz;

class UyarilarEkrani extends StatelessWidget {
  const UyarilarEkrani({super.key, required this.yonetici});

  final TakipYoneticisi yonetici;

  static IconData _ikon(UyariTuru tur) {
    switch (tur) {
      case UyariTuru.dusukSarj:
        return Icons.battery_alert;
      case UyariTuru.sarjDususu:
        return Icons.trending_down;
      case UyariTuru.sicaklik:
        return Icons.thermostat;
      case UyariTuru.ram:
        return Icons.memory;
      case UyariTuru.anomali:
        return Icons.show_chart;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: yonetici,
      builder: (context, _) {
        final uyarilar = yonetici.uyarilar;
        if (uyarilar.isEmpty) {
          return const Center(child: Text('Henüz uyarı yok.'));
        }
        return ListView.separated(
          itemCount: uyarilar.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, i) {
            final u = uyarilar[i];
            return ListTile(
              leading: Icon(_ikon(u.tur),
                  color: Theme.of(context).colorScheme.error),
              title: Text(u.tur.baslik),
              subtitle: Text(u.mesaj),
              trailing: Text(
                  '${u.zaman.day}.${u.zaman.month}\n${saatYaz(u.zaman)}',
                  textAlign: TextAlign.right),
            );
          },
        );
      },
    );
  }
}
