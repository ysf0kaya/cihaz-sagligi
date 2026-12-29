/// Cihazdan tek seferde okunan canlı değerler.
class Olcum {
  const Olcum({
    required this.zaman,
    required this.sarj,
    required this.sarjaTakili,
    required this.sicaklik,
    required this.voltaj,
    required this.saglik,
    required this.ramToplam,
    required this.ramBos,
    required this.cpuCekirdek,
    required this.cpuUygulama,
    required this.cpuFrekans,
    required this.model,
    required this.androidSurumu,
  });

  factory Olcum.fromMap(Map<String, dynamic> m, DateTime zaman) {
    return Olcum(
      zaman: zaman,
      sarj: (m['sarj'] as num).toInt(),
      sarjaTakili: m['sarjaTakili'] as bool,
      sicaklik: (m['sicaklik'] as num).toDouble(),
      voltaj: (m['voltaj'] as num).toDouble(),
      saglik: m['saglik'] as String,
      ramToplam: (m['ramToplam'] as num).toInt(),
      ramBos: (m['ramBos'] as num).toInt(),
      cpuCekirdek: (m['cpuCekirdek'] as num).toInt(),
      cpuUygulama: (m['cpuUygulama'] as num).toDouble(),
      cpuFrekans: (m['cpuFrekans'] as num?)?.toInt(),
      model: m['model'] as String,
      androidSurumu: m['androidSurumu'] as String,
    );
  }

  final DateTime zaman;
  final int sarj; // %
  final bool sarjaTakili;
  final double sicaklik; // °C
  final double voltaj; // V
  final String saglik;
  final int ramToplam; // bayt
  final int ramBos; // bayt
  final int cpuCekirdek;
  final double cpuUygulama; // Yalnızca bu uygulamanın CPU kullanımı, %
  final int? cpuFrekans; // MHz, okunamıyorsa null
  final String model;
  final String androidSurumu;

  double get ramYuzde =>
      ramToplam == 0 ? 0 : (ramToplam - ramBos) * 100 / ramToplam;

  KayitliOlcum get kayit => KayitliOlcum(
        zaman: zaman,
        sarj: sarj.toDouble(),
        sicaklik: sicaklik,
        ram: ramYuzde,
        cpu: cpuUygulama,
      );
}

/// Veritabanında saklanan ve grafiklerde kullanılan özet ölçüm.
class KayitliOlcum {
  const KayitliOlcum({
    required this.zaman,
    required this.sarj,
    required this.sicaklik,
    required this.ram,
    required this.cpu,
  });

  factory KayitliOlcum.fromMap(Map<String, dynamic> m) {
    return KayitliOlcum(
      zaman: DateTime.fromMillisecondsSinceEpoch((m['zaman'] as num).toInt()),
      sarj: (m['sarj'] as num).toDouble(),
      sicaklik: (m['sicaklik'] as num).toDouble(),
      ram: (m['ram'] as num).toDouble(),
      cpu: (m['cpu'] as num).toDouble(),
    );
  }

  final DateTime zaman;
  final double sarj;
  final double sicaklik;
  final double ram;
  final double cpu;

  Map<String, Object> toMap() => {
        'zaman': zaman.millisecondsSinceEpoch,
        'sarj': sarj.round(),
        'sicaklik': sicaklik,
        'ram': ram,
        'cpu': cpu,
      };
}
