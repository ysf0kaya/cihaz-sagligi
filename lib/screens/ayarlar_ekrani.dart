import 'package:flutter/material.dart';

import '../models/ayarlar.dart';
import '../services/takip_yoneticisi.dart';

class AyarlarEkrani extends StatelessWidget {
  const AyarlarEkrani({super.key, required this.yonetici});

  final TakipYoneticisi yonetici;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: yonetici,
      builder: (context, _) {
        final a = yonetici.ayarlar;
        return ListView(
          padding: const EdgeInsets.symmetric(vertical: 16),
          children: [
            _sinir('Düşük şarj sınırı', '%${a.dusukSarj.round()}', a.dusukSarj,
                5, 50, (d) => a.copyWith(dusukSarj: d)),
            _sinir('Sıcaklık sınırı', '${a.yuksekSicaklik.round()} °C',
                a.yuksekSicaklik, 30, 60, (d) => a.copyWith(yuksekSicaklik: d)),
            _sinir('RAM sınırı', '%${a.yuksekRam.round()}', a.yuksekRam, 50,
                100, (d) => a.copyWith(yuksekRam: d)),
            const Divider(),
            SwitchListTile(
              title: const Text('Bildirimler'),
              subtitle: const Text('Uyarı oluşunca bildirim göster'),
              value: a.bildirimAcik,
              onChanged: (v) =>
                  yonetici.ayarlariDegistir(a.copyWith(bildirimAcik: v)),
            ),
            SwitchListTile(
              title: const Text('Olağan dışı değişim tespiti'),
              subtitle: const Text('Ani RAM ve şarj değişimlerini izle'),
              value: a.anomaliAcik,
              onChanged: (v) =>
                  yonetici.ayarlariDegistir(a.copyWith(anomaliAcik: v)),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.delete_outline),
              title: const Text('Tüm kayıtları sil'),
              onTap: () => _silmeyiOnayla(context),
            ),
          ],
        );
      },
    );
  }

  Widget _sinir(String baslik, String yazi, double deger, double enAz,
      double enCok, Ayarlar Function(double) degistir) {
    return ListTile(
      title: Row(
        children: [Expanded(child: Text(baslik)), Text(yazi)],
      ),
      subtitle: Slider(
        value: deger.clamp(enAz, enCok).toDouble(),
        min: enAz,
        max: enCok,
        divisions: (enCok - enAz).round(),
        onChanged: (d) =>
            yonetici.ayarlariDegistir(degistir(d.roundToDouble())),
      ),
    );
  }

  Future<void> _silmeyiOnayla(BuildContext context) async {
    final onay = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Kayıtlar silinsin mi?'),
        content: const Text('Tüm ölçümler ve uyarılar kalıcı olarak silinir.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (onay == true) await yonetici.verileriSil();
  }
}
