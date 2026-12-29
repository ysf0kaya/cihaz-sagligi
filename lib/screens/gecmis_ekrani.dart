import 'package:flutter/material.dart';

import '../models/olcum.dart';
import '../services/takip_yoneticisi.dart';
import '../widgets/cizgi_grafik.dart';

class GecmisEkrani extends StatefulWidget {
  const GecmisEkrani({super.key, required this.yonetici});

  final TakipYoneticisi yonetici;

  @override
  State<GecmisEkrani> createState() => _GecmisEkraniState();
}

class _GecmisEkraniState extends State<GecmisEkrani> {
  int _saat = 1;
  late Future<List<KayitliOlcum>> _veri;

  @override
  void initState() {
    super.initState();
    _veri = _getir();
  }

  Future<List<KayitliOlcum>> _getir() =>
      widget.yonetici.gecmis(Duration(hours: _saat));

  Future<void> _yenile() async {
    final yeni = _getir();
    setState(() {
      _veri = yeni;
    });
    await yeni;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 8, 0),
          child: Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 8,
                  children: [
                    for (final s in const [1, 6, 24])
                      ChoiceChip(
                        label: Text('$s saat'),
                        selected: _saat == s,
                        onSelected: (_) {
                          _saat = s;
                          _yenile();
                        },
                      ),
                  ],
                ),
              ),
              IconButton(
                onPressed: _yenile,
                icon: const Icon(Icons.refresh),
                tooltip: 'Yenile',
              ),
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder<List<KayitliOlcum>>(
            future: _veri,
            builder: (context, sonuc) {
              if (sonuc.hasError) {
                return Center(
                    child: Text('Geçmiş okunamadı: ${sonuc.error}'));
              }
              final veri = sonuc.data;
              if (veri == null) {
                return const Center(child: CircularProgressIndicator());
              }
              if (veri.length < 2) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Grafik için henüz yeterli kayıt yok.\n'
                      'Uygulama açıkken 15 saniyede bir kayıt alınır.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _grafik('Şarj', '%', Colors.green, veri, (o) => o.sarj),
                  _grafik('Batarya sıcaklığı', '°C', Colors.red, veri,
                      (o) => o.sicaklik),
                  _grafik('RAM', '%', Colors.blue, veri, (o) => o.ram),
                  _grafik('CPU (bu uygulama)', '%', Colors.orange, veri,
                      (o) => o.cpu),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _grafik(String baslik, String birim, Color renk,
      List<KayitliOlcum> veri, double Function(KayitliOlcum) sec) {
    return CizgiGrafik(
      baslik: baslik,
      birim: birim,
      renk: renk,
      noktalar: [for (final o in veri) Nokta(o.zaman, sec(o))],
    );
  }
}
