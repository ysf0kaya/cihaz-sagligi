import 'package:flutter/material.dart';

import '../services/takip_yoneticisi.dart';
import '../widgets/metrik_karti.dart';

class AnaEkran extends StatelessWidget {
  const AnaEkran({super.key, required this.yonetici});

  final TakipYoneticisi yonetici;

  static String _gb(int bayt) =>
      '${(bayt / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';

  @override
  Widget build(BuildContext context) {
    // ListenableBuilder, yönetici haber verdikçe bu bölümü yeniden çizer.
    return ListenableBuilder(
      listenable: yonetici,
      builder: (context, _) {
        final o = yonetici.sonOlcum;
        final hata = yonetici.hata;
        if (o == null) {
          return Center(
            child: hata == null
                ? const CircularProgressIndicator()
                : Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(hata, textAlign: TextAlign.center),
                  ),
          );
        }
        final frekans = o.cpuFrekans;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(o.model, style: Theme.of(context).textTheme.titleLarge),
            Text('Android ${o.androidSurumu}'),
            const SizedBox(height: 16),
            if (hata != null) ...[
              Text(hata,
                  style:
                      TextStyle(color: Theme.of(context).colorScheme.error)),
              const SizedBox(height: 12),
            ],
            MetrikKarti(
              ikon: o.sarjaTakili
                  ? Icons.battery_charging_full
                  : Icons.battery_full,
              baslik: 'Şarj',
              deger: '%${o.sarj}',
              oran: o.sarj / 100,
              renk: Colors.green,
              detaylar: {
                'Durum': o.sarjaTakili ? 'Şarja takılı' : 'Pilde çalışıyor',
                'Sıcaklık': '${o.sicaklik.toStringAsFixed(1)} °C',
                'Voltaj': '${o.voltaj.toStringAsFixed(2)} V',
                'Pil sağlığı': o.saglik,
              },
            ),
            MetrikKarti(
              ikon: Icons.memory,
              baslik: 'RAM',
              deger: '%${o.ramYuzde.toStringAsFixed(0)}',
              oran: o.ramYuzde / 100,
              renk: Colors.blue,
              detaylar: {
                'Kullanılan': _gb(o.ramToplam - o.ramBos),
                'Boş': _gb(o.ramBos),
                'Toplam': _gb(o.ramToplam),
              },
            ),
            MetrikKarti(
              ikon: Icons.speed,
              baslik: 'CPU (bu uygulama)',
              deger: '%${o.cpuUygulama.toStringAsFixed(1)}',
              oran: o.cpuUygulama / 100,
              renk: Colors.orange,
              detaylar: {
                'Çekirdek sayısı': '${o.cpuCekirdek}',
                'Ortalama frekans':
                    frekans == null ? 'Okunamıyor' : '$frekans MHz',
              },
            ),
            Text(
              'Android 8 ve sonrası, uygulamaların toplam CPU kullanımını '
              'okumasına izin vermez.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        );
      },
    );
  }
}
