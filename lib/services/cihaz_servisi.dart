import 'package:flutter/services.dart';

import '../models/ayarlar.dart';
import '../models/olcum.dart';
import '../models/uyari.dart';

/// Kotlin tarafındaki MainActivity ile konuşan sınıf.
///
/// Dart, Android API'lerine doğrudan erişemez. MethodChannel, Dart'tan
/// gönderilen isteği Kotlin'e iletir ve cevabı geri getirir.
class CihazServisi {
  static const _kanal = MethodChannel('cihaz_sagligi/sistem');

  Future<Olcum> olcumAl() async {
    final m = await _kanal.invokeMapMethod<String, dynamic>('olcumAl');
    return Olcum.fromMap(m!, DateTime.now());
  }

  Future<void> olcumKaydet(KayitliOlcum olcum) =>
      _kanal.invokeMethod<void>('olcumKaydet', olcum.toMap());

  Future<List<KayitliOlcum>> olcumleriGetir(Duration sure) async {
    final satirlar = await _kanal.invokeListMethod<Object?>('olcumleriGetir', {
      'baslangic': DateTime.now().subtract(sure).millisecondsSinceEpoch,
    });
    return _mapListesi(satirlar).map(KayitliOlcum.fromMap).toList();
  }

  Future<void> uyariKaydet(Uyari uyari) =>
      _kanal.invokeMethod<void>('uyariKaydet', uyari.toMap());

  Future<List<Uyari>> uyarilariGetir() async {
    final satirlar =
        await _kanal.invokeListMethod<Object?>('uyarilariGetir');
    return _mapListesi(satirlar).map(Uyari.fromMap).toList();
  }

  Future<void> eskileriSil(Duration sure) =>
      _kanal.invokeMethod<void>('eskileriSil', {
        'sinir': DateTime.now().subtract(sure).millisecondsSinceEpoch,
      });

  Future<void> hepsiniSil() => _kanal.invokeMethod<void>('hepsiniSil');

  Future<Ayarlar> ayarlariOku() async {
    final json = await _kanal.invokeMethod<String>('ayarOku');
    return json == null ? const Ayarlar() : Ayarlar.fromJson(json);
  }

  Future<void> ayarlariYaz(Ayarlar ayarlar) =>
      _kanal.invokeMethod<void>('ayarYaz', {'json': ayarlar.toJson()});

  Future<void> bildirimIzniIste() =>
      _kanal.invokeMethod<void>('bildirimIzniIste');

  Future<void> bildirimGoster(Uyari uyari) =>
      _kanal.invokeMethod<void>('bildirimGoster', {
        'id': uyari.tur.index,
        'baslik': uyari.tur.baslik,
        'metin': uyari.mesaj,
      });

  List<Map<String, dynamic>> _mapListesi(List<Object?>? satirlar) => [
        for (final satir in satirlar ?? const <Object?>[])
          Map<String, dynamic>.from(satir! as Map),
      ];
}
