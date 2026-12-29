import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/ayarlar.dart';
import '../models/olcum.dart';
import '../models/uyari.dart';
import 'analiz.dart';
import 'cihaz_servisi.dart';

/// Uygulamanın durumunu tutar: düzenli ölçüm alır, kaydeder, uyarı üretir ve
/// notifyListeners() ile ekranlara "yeniden çiz" haberi verir.
class TakipYoneticisi extends ChangeNotifier {
  TakipYoneticisi(this._servis);

  static const olcumAraligi = Duration(seconds: 3);
  static const kayitAraligi = Duration(seconds: 15);
  static const uyariBeklemesi = Duration(minutes: 1);
  static const saklamaSuresi = Duration(days: 7);
  static const sarjPenceresi = Duration(minutes: 10);
  static const _ramPenceresi = 40;

  final CihazServisi _servis;
  final List<double> _ramGecmisi = [];
  final List<Olcum> _sarjGecmisi = [];
  final Set<UyariTuru> _etkin = {};
  final Map<UyariTuru, DateTime> _sonUyari = {};
  Timer? _zamanlayici;
  DateTime? _sonKayit;
  bool _okuyor = false;

  Olcum? sonOlcum;
  Ayarlar ayarlar = const Ayarlar();
  List<Uyari> uyarilar = [];
  String? hata;

  Future<void> baslat() async {
    // Zamanlayıcı önce kurulur; aşağıdaki adımlar hata verse bile ölçüm sürer.
    _zamanlayici ??= Timer.periodic(olcumAraligi, (_) => olc());
    try {
      ayarlar = await _servis.ayarlariOku();
      uyarilar = await _servis.uyarilariGetir();
      await _servis.eskileriSil(saklamaSuresi);
      await _servis.bildirimIzniIste();
    } catch (e) {
      hata = 'Başlangıç verileri okunamadı: $e';
    }
    await olc();
  }

  Future<void> olc() async {
    if (_okuyor) return; // Önceki ölçüm bitmeden yenisi başlamasın.
    _okuyor = true;
    try {
      final olcum = await _servis.olcumAl();
      sonOlcum = olcum;
      hata = null;

      final sonKayit = _sonKayit;
      if (sonKayit == null ||
          olcum.zaman.difference(sonKayit) >= kayitAraligi) {
        _sonKayit = olcum.zaman;
        await _servis.olcumKaydet(olcum.kayit);
      }

      await _uyarilariIsle(olcum);
      _ramGecmisi.add(olcum.ramYuzde);
      if (_ramGecmisi.length > _ramPenceresi) _ramGecmisi.removeAt(0);
      _sarjGecmisi.add(olcum);
    } catch (e) {
      hata = 'Cihaz bilgisi okunamadı: $e';
    } finally {
      _okuyor = false;
      notifyListeners();
    }
  }

  Future<void> _uyarilariIsle(Olcum olcum) async {
    _sarjGecmisi.removeWhere(
        (o) => olcum.zaman.difference(o.zaman) > sarjPenceresi);
    final enYuksekSarj = _sarjGecmisi.isEmpty
        ? null
        : _sarjGecmisi.map((o) => o.sarj).reduce(max);
    final bulunan = uyarilariBul(olcum, ayarlar, _ramGecmisi,
        oncekiEnYuksekSarj: enYuksekSarj);
    // Durumu düzelen uyarılar yeniden tetiklenebilir hâle gelir.
    _etkin.removeWhere((tur) => !bulunan.containsKey(tur));

    for (final girdi in bulunan.entries) {
      final son = _sonUyari[girdi.key];
      final cokYeni =
          son != null && olcum.zaman.difference(son) < uyariBeklemesi;
      if (_etkin.contains(girdi.key) || cokYeni) continue;

      _etkin.add(girdi.key);
      _sonUyari[girdi.key] = olcum.zaman;
      final uyari =
          Uyari(zaman: olcum.zaman, tur: girdi.key, mesaj: girdi.value);
      uyarilar = [uyari, ...uyarilar];
      await _servis.uyariKaydet(uyari);
      if (ayarlar.bildirimAcik) await _servis.bildirimGoster(uyari);
    }
  }

  Future<List<KayitliOlcum>> gecmis(Duration sure) =>
      _servis.olcumleriGetir(sure);

  Future<void> ayarlariDegistir(Ayarlar yeni) async {
    ayarlar = yeni;
    notifyListeners();
    await _servis.ayarlariYaz(yeni);
  }

  Future<void> verileriSil() async {
    await _servis.hepsiniSil();
    uyarilar = [];
    notifyListeners();
  }

  @override
  void dispose() {
    _zamanlayici?.cancel();
    super.dispose();
  }
}
