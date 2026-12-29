# Cihaz Sağlığı

Android cihazın şarj, RAM ve CPU durumunu izleyen Flutter uygulaması.
Mobil Programlama dersi projesi.

## Özellikler

- **Durum:** şarj, batarya sıcaklığı, voltaj, RAM ve CPU bilgileri (3 saniyede bir)
- **Geçmiş:** son 1, 6 ve 24 saatin grafikleri (SQLite'a 15 saniyede bir kayıt)
- **Uyarılar:** düşük şarj, hızlı şarj düşüşü (10 dakikada en az 10 puan), yüksek sıcaklık ve yüksek RAM bildirimleri
- **Olağan dışı değişim tespiti:** RAM kullanımındaki ani sıçramaları 3σ yöntemiyle bulma
- **Ayarlar:** uyarı sınırlarını değiştirme, kayıtları silme

## Mimari

```
Ekranlar (lib/screens)  →  TakipYoneticisi  →  CihazServisi
                                                   │ MethodChannel
                                                   ▼
                              MainActivity.kt → SistemOkuyucu.kt (Android API)
                                             → Veritabani.kt (SQLite)
```

Arayüz ve iş mantığı Dart ile, Android API erişimi Kotlin ile yazıldı.
Flutter dışında ek paket kullanılmadı.

## Çalıştırma

Gereken Android dosyaları ilk seferde üretilir; var olan dosyalar değişmez:

```
flutter create --org com.ysf0kaya --project-name cihaz_sagligi --platforms=android .
flutter run
```

Testler: `flutter test`

## Emülatörde deneme

Uygulama açıkken başka bir terminalde:

```
adb shell dumpsys battery unplug
adb shell dumpsys battery set level 12
adb shell dumpsys battery set temp 450
adb shell dumpsys battery reset
```

Sırasıyla şarjı çıkarır, seviyeyi %12 yapar, sıcaklığı 45 °C yapar ve gerçek değerlere döner.

## Bilinen sınırlar

- Android 8 ve sonrası `/proc/stat` dosyasını uygulamalara kapattığı için toplam CPU
  kullanımı gösterilemez. Gösterilen yüzde yalnızca bu uygulamaya aittir.
- CPU frekansı emülatörde ve bazı telefonlarda okunamaz.
- Ölçümler uygulama açıkken alınır; arka plan servisi yoktur.
- Emülatördeki şarj ve sıcaklık değerleri gerçek değildir.
