import 'dart:math';

import '../models/ayarlar.dart';
import '../models/olcum.dart';
import '../models/uyari.dart';

/// 3σ kuralı: yeni değer, önceki değerlerin ortalamasından üç standart
/// sapmadan fazla uzaksa olağan dışı sayılır.
///
/// [enAzFark], değerler neredeyse sabitken (σ ≈ 0) küçücük oynamaların
/// alarm vermesini engeller.
bool anomaliMi(List<double> onceki, double yeni,
    {int enAzVeri = 20, double enAzFark = 5}) {
  if (onceki.length < enAzVeri) return false;
  final ortalama = onceki.reduce((a, b) => a + b) / onceki.length;
  final varyans =
      onceki.map((d) => pow(d - ortalama, 2)).reduce((a, b) => a + b) /
          onceki.length;
  final fark = (yeni - ortalama).abs();
  return fark >= enAzFark && fark > 3 * sqrt(varyans);
}

/// Son 10 dakikada bu kadar puanlık düşüş "hızlı" sayılır.
/// Oyun gibi yoğun kullanımda 5 puan normal olabildiği için sınır 10 seçildi.
const hizliDususSiniri = 10;

/// Ölçüme göre şu anda geçerli olan uyarıları bulur.
///
/// [oncekiEnYuksekSarj], son 10 dakikada görülen en yüksek şarj yüzdesidir.
Map<UyariTuru, String> uyarilariBul(
    Olcum olcum, Ayarlar ayarlar, List<double> oncekiRam,
    {int? oncekiEnYuksekSarj}) {
  final ram = olcum.ramYuzde;
  final dusus =
      oncekiEnYuksekSarj == null ? 0 : oncekiEnYuksekSarj - olcum.sarj;
  return {
    if (!olcum.sarjaTakili && olcum.sarj <= ayarlar.dusukSarj)
      UyariTuru.dusukSarj: 'Şarj %${olcum.sarj} seviyesine düştü.',
    if (ayarlar.anomaliAcik &&
        !olcum.sarjaTakili &&
        dusus >= hizliDususSiniri)
      UyariTuru.sarjDususu:
          'Şarj kısa sürede %$oncekiEnYuksekSarj seviyesinden '
              '%${olcum.sarj} seviyesine düştü.',
    if (olcum.sicaklik >= ayarlar.yuksekSicaklik)
      UyariTuru.sicaklik:
          'Batarya sıcaklığı ${olcum.sicaklik.toStringAsFixed(1)} °C oldu.',
    if (ram >= ayarlar.yuksekRam)
      UyariTuru.ram: 'RAM kullanımı %${ram.toStringAsFixed(0)} oldu.',
    if (ayarlar.anomaliAcik && anomaliMi(oncekiRam, ram))
      UyariTuru.anomali:
          'RAM kullanımı aniden %${ram.toStringAsFixed(0)} seviyesine geldi.',
  };
}
