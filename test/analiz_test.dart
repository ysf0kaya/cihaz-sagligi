import 'package:cihaz_sagligi/models/ayarlar.dart';
import 'package:cihaz_sagligi/models/olcum.dart';
import 'package:cihaz_sagligi/models/uyari.dart';
import 'package:cihaz_sagligi/services/analiz.dart';
import 'package:flutter_test/flutter_test.dart';

Olcum olcum({
  int sarj = 80,
  bool sarjaTakili = false,
  double sicaklik = 25,
  int ramBos = 50,
}) {
  return Olcum(
    zaman: DateTime(2026, 12, 29),
    sarj: sarj,
    sarjaTakili: sarjaTakili,
    sicaklik: sicaklik,
    voltaj: 4,
    saglik: 'İyi',
    ramToplam: 100,
    ramBos: ramBos,
    cpuCekirdek: 4,
    cpuUygulama: 1,
    cpuFrekans: null,
    model: 'Test',
    androidSurumu: '15',
  );
}

void main() {
  group('anomaliMi', () {
    final sakin = List.generate(30, (i) => i.isEven ? 50.0 : 51.0);

    test('normal değerde alarm vermez', () {
      expect(anomaliMi(sakin, 51), isFalse);
    });
    test('ani sıçramayı yakalar', () {
      expect(anomaliMi(sakin, 70), isTrue);
    });
    test('yeterli veri yoksa karar vermez', () {
      expect(anomaliMi([50, 51], 90), isFalse);
    });
    test('küçük farkları yok sayar', () {
      expect(anomaliMi(List.filled(30, 50.0), 53), isFalse);
    });
  });

  group('uyarilariBul', () {
    const ayarlar = Ayarlar();

    test('normal durumda uyarı yok', () {
      expect(uyarilariBul(olcum(), ayarlar, []), isEmpty);
    });
    test('düşük şarjda uyarır', () {
      expect(uyarilariBul(olcum(sarj: 15), ayarlar, []).keys,
          [UyariTuru.dusukSarj]);
    });
    test('şarj olurken düşük şarj uyarısı vermez', () {
      expect(uyarilariBul(olcum(sarj: 15, sarjaTakili: true), ayarlar, []),
          isEmpty);
    });
    test('hızlı şarj düşüşünü yakalar', () {
      expect(
        uyarilariBul(olcum(sarj: 60), ayarlar, [], oncekiEnYuksekSarj: 80)
            .keys,
        [UyariTuru.sarjDususu],
      );
    });
    test('yoğun kullanımdaki 5 puanlık düşüşte uyarmaz', () {
      expect(
        uyarilariBul(olcum(sarj: 75), ayarlar, [], oncekiEnYuksekSarj: 80),
        isEmpty,
      );
    });
    test('yüksek sıcaklık ve RAM birlikte yakalanır', () {
      expect(
        uyarilariBul(olcum(sicaklik: 45, ramBos: 5), ayarlar, []).keys,
        [UyariTuru.sicaklik, UyariTuru.ram],
      );
    });
  });

  test('ayarlar JSON olarak kaydedilip geri okunur', () {
    final a = Ayarlar.fromJson(const Ayarlar(dusukSarj: 30).toJson());
    expect(a.dusukSarj, 30);
    expect(a.bildirimAcik, isTrue);
  });
}
