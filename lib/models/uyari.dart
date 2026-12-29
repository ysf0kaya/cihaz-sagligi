enum UyariTuru {
  dusukSarj('Düşük şarj'),
  sarjDususu('Hızlı şarj düşüşü'),
  sicaklik('Yüksek sıcaklık'),
  ram('Yüksek RAM kullanımı'),
  anomali('Olağan dışı RAM değişimi');

  const UyariTuru(this.baslik);
  final String baslik;
}

class Uyari {
  const Uyari({required this.zaman, required this.tur, required this.mesaj});

  factory Uyari.fromMap(Map<String, dynamic> m) {
    return Uyari(
      zaman: DateTime.fromMillisecondsSinceEpoch((m['zaman'] as num).toInt()),
      tur: UyariTuru.values.byName(m['tur'] as String),
      mesaj: m['mesaj'] as String,
    );
  }

  final DateTime zaman;
  final UyariTuru tur;
  final String mesaj;

  Map<String, Object> toMap() => {
        'zaman': zaman.millisecondsSinceEpoch,
        'tur': tur.name,
        'mesaj': mesaj,
      };
}
