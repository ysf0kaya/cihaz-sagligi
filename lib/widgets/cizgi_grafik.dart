import 'dart:math';

import 'package:flutter/material.dart';

class Nokta {
  const Nokta(this.zaman, this.deger);
  final DateTime zaman;
  final double deger;
}

/// Ek paket kullanmadan CustomPainter ile çizilen çizgi grafik.
class CizgiGrafik extends StatelessWidget {
  const CizgiGrafik({
    super.key,
    required this.baslik,
    required this.birim,
    required this.noktalar,
    required this.renk,
  });

  final String baslik;
  final String birim;
  final List<Nokta> noktalar;
  final Color renk;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final degerler = noktalar.map((n) => n.deger).toList();
    final enAz = degerler.reduce(min);
    final enCok = degerler.reduce(max);
    final ortalama = degerler.reduce((a, b) => a + b) / degerler.length;
    final kucuk = tema.textTheme.bodySmall;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$baslik ($birim)', style: tema.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              'En az ${enAz.toStringAsFixed(1)}  ·  '
              'Ortalama ${ortalama.toStringAsFixed(1)}  ·  '
              'En çok ${enCok.toStringAsFixed(1)}',
              style: kucuk,
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 120,
              width: double.infinity,
              child: CustomPaint(
                painter: _GrafikCizici(
                  noktalar: noktalar,
                  renk: renk,
                  izgara: tema.colorScheme.outlineVariant,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(saatYaz(noktalar.first.zaman), style: kucuk),
                Text(saatYaz(noktalar.last.zaman), style: kucuk),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

String saatYaz(DateTime z) =>
    '${z.hour.toString().padLeft(2, '0')}:${z.minute.toString().padLeft(2, '0')}';

class _GrafikCizici extends CustomPainter {
  const _GrafikCizici({
    required this.noktalar,
    required this.renk,
    required this.izgara,
  });

  final List<Nokta> noktalar;
  final Color renk;
  final Color izgara;

  @override
  void paint(Canvas canvas, Size size) {
    final izgaraKalemi = Paint()
      ..color = izgara
      ..strokeWidth = 1;
    for (var i = 0; i <= 2; i++) {
      final y = size.height * i / 2;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), izgaraKalemi);
    }

    var enAz = noktalar.map((n) => n.deger).reduce(min);
    var enCok = noktalar.map((n) => n.deger).reduce(max);
    // Değerler birbirine çok yakınsa küçük oynamaları abartmamak için
    // dikey aralık en az 2 birim tutulur.
    if (enCok - enAz < 2) {
      final orta = (enAz + enCok) / 2;
      enAz = orta - 1;
      enCok = orta + 1;
    }

    final ilk = noktalar.first.zaman.millisecondsSinceEpoch;
    final sure = max(1, noktalar.last.zaman.millisecondsSinceEpoch - ilk);
    final yol = Path();
    for (var i = 0; i < noktalar.length; i++) {
      final n = noktalar[i];
      final x =
          (n.zaman.millisecondsSinceEpoch - ilk) / sure * size.width;
      final y = size.height * (1 - (n.deger - enAz) / (enCok - enAz));
      if (i == 0) {
        yol.moveTo(x, y);
      } else {
        yol.lineTo(x, y);
      }
    }
    canvas.drawPath(
      yol,
      Paint()
        ..color = renk
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_GrafikCizici eski) =>
      eski.noktalar != noktalar || eski.renk != renk || eski.izgara != izgara;
}
