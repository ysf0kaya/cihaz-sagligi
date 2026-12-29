package com.ysf0kaya.cihaz_sagligi

import android.Manifest
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/** Dart kodu ile Android arasındaki köprü (platform channel). */
class MainActivity : FlutterActivity() {
    private lateinit var okuyucu: SistemOkuyucu
    private lateinit var veritabani: Veritabani

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        okuyucu = SistemOkuyucu(applicationContext)
        veritabani = Veritabani(applicationContext)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "cihaz_sagligi/sistem")
            .setMethodCallHandler { call, result ->
                try {
                    cagriyiIsle(call, result)
                } catch (e: Exception) {
                    result.error("HATA", e.message, null)
                }
            }
    }

    private fun cagriyiIsle(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "olcumAl" -> result.success(okuyucu.oku())
            "olcumKaydet" -> {
                veritabani.olcumEkle(
                    sayi(call, "zaman").toLong(),
                    sayi(call, "sarj").toInt(),
                    sayi(call, "sicaklik").toDouble(),
                    sayi(call, "ram").toDouble(),
                    sayi(call, "cpu").toDouble()
                )
                result.success(null)
            }
            "olcumleriGetir" ->
                result.success(veritabani.olcumleriGetir(sayi(call, "baslangic").toLong()))
            "uyariKaydet" -> {
                veritabani.uyariEkle(
                    sayi(call, "zaman").toLong(), metin(call, "tur"), metin(call, "mesaj")
                )
                result.success(null)
            }
            "uyarilariGetir" -> result.success(veritabani.uyarilariGetir())
            "eskileriSil" -> {
                veritabani.eskileriSil(sayi(call, "sinir").toLong())
                result.success(null)
            }
            "hepsiniSil" -> {
                veritabani.hepsiniSil()
                result.success(null)
            }
            "ayarOku" -> result.success(tercihler().getString("ayarlar", null))
            "ayarYaz" -> {
                tercihler().edit().putString("ayarlar", metin(call, "json")).apply()
                result.success(null)
            }
            "bildirimIzniIste" -> {
                if (Build.VERSION.SDK_INT >= 33) {
                    requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 1)
                }
                result.success(null)
            }
            "bildirimGoster" -> {
                bildirimGoster(sayi(call, "id").toInt(), metin(call, "baslik"), metin(call, "metin"))
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private fun sayi(call: MethodCall, ad: String): Number =
        call.argument<Number>(ad) ?: throw IllegalArgumentException("$ad eksik")

    private fun metin(call: MethodCall, ad: String): String =
        call.argument<String>(ad) ?: throw IllegalArgumentException("$ad eksik")

    private fun tercihler() = getSharedPreferences("ayarlar", Context.MODE_PRIVATE)

    private fun bildirimGoster(id: Int, baslik: String, metin: String) {
        val yonetici = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val olusturucu = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            yonetici.createNotificationChannel(
                NotificationChannel(
                    "uyarilar", "Cihaz uyarıları", NotificationManager.IMPORTANCE_HIGH
                )
            )
            Notification.Builder(this, "uyarilar")
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
        }
        yonetici.notify(
            id,
            olusturucu
                .setSmallIcon(android.R.drawable.stat_sys_warning)
                .setContentTitle(baslik)
                .setContentText(metin)
                .setAutoCancel(true)
                .build()
        )
    }

    override fun onDestroy() {
        if (::veritabani.isInitialized) veritabani.close()
        super.onDestroy()
    }
}
