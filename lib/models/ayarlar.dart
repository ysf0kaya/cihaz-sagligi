import 'dart:convert';

/// Kullanıcının belirlediği uyarı sınırları.
class Ayarlar {
  const Ayarlar({
    this.dusukSarj = 20,
    this.yuksekSicaklik = 40,
    this.yuksekRam = 90,
    this.bildirimAcik = true,
    this.anomaliAcik = true,
  });

  factory Ayarlar.fromJson(String metin) {
    final m = jsonDecode(metin) as Map<String, dynamic>;
    return Ayarlar(
      dusukSarj: (m['dusukSarj'] as num).toDouble(),
      yuksekSicaklik: (m['yuksekSicaklik'] as num).toDouble(),
      yuksekRam: (m['yuksekRam'] as num).toDouble(),
      bildirimAcik: m['bildirimAcik'] as bool,
      anomaliAcik: m['anomaliAcik'] as bool,
    );
  }

  final double dusukSarj;
  final double yuksekSicaklik;
  final double yuksekRam;
  final bool bildirimAcik;
  final bool anomaliAcik;

  String toJson() => jsonEncode({
        'dusukSarj': dusukSarj,
        'yuksekSicaklik': yuksekSicaklik,
        'yuksekRam': yuksekRam,
        'bildirimAcik': bildirimAcik,
        'anomaliAcik': anomaliAcik,
      });

  Ayarlar copyWith({
    double? dusukSarj,
    double? yuksekSicaklik,
    double? yuksekRam,
    bool? bildirimAcik,
    bool? anomaliAcik,
  }) {
    return Ayarlar(
      dusukSarj: dusukSarj ?? this.dusukSarj,
      yuksekSicaklik: yuksekSicaklik ?? this.yuksekSicaklik,
      yuksekRam: yuksekRam ?? this.yuksekRam,
      bildirimAcik: bildirimAcik ?? this.bildirimAcik,
      anomaliAcik: anomaliAcik ?? this.anomaliAcik,
    );
  }
}
