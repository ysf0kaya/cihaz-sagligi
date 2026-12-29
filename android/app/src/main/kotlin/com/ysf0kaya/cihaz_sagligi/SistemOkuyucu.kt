package com.ysf0kaya.cihaz_sagligi

import android.app.ActivityManager
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.BatteryManager
import android.os.Build
import android.os.Process
import android.os.SystemClock
import java.io.File

/** Şarj, RAM ve CPU bilgilerini Android API'lerinden okur. */
class SistemOkuyucu(private val context: Context) {
    private var oncekiCpuMs = Process.getElapsedCpuTime()
    private var oncekiZamanMs = SystemClock.elapsedRealtime()

    fun oku(): Map<String, Any?> {
        val sonuc = HashMap<String, Any?>()
        sarjOku(sonuc)
        ramOku(sonuc)
        cpuOku(sonuc)
        sonuc["model"] = "${Build.MANUFACTURER} ${Build.MODEL}"
        sonuc["androidSurumu"] = Build.VERSION.RELEASE
        return sonuc
    }

    private fun sarjOku(sonuc: HashMap<String, Any?>) {
        // Alıcı vermeden kayıt olunca Android son şarj durumunu hemen döndürür.
        val bilgi: Intent? =
            context.registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
        val seviye = bilgi?.getIntExtra(BatteryManager.EXTRA_LEVEL, 0) ?: 0
        val olcek = bilgi?.getIntExtra(BatteryManager.EXTRA_SCALE, 100) ?: 100
        val kaynak = bilgi?.getIntExtra(BatteryManager.EXTRA_PLUGGED, 0) ?: 0
        val saglik = bilgi?.getIntExtra(BatteryManager.EXTRA_HEALTH, 0) ?: 0

        sonuc["sarj"] = if (olcek > 0) seviye * 100 / olcek else 0
        // 0: pilde çalışıyor. Diğer değerler priz, USB veya kablosuz şarj demektir.
        sonuc["sarjaTakili"] = kaynak != 0
        // Android sıcaklığı 0,1 °C, voltajı ise milivolt cinsinden verir.
        sonuc["sicaklik"] = (bilgi?.getIntExtra(BatteryManager.EXTRA_TEMPERATURE, 0) ?: 0) / 10.0
        sonuc["voltaj"] = (bilgi?.getIntExtra(BatteryManager.EXTRA_VOLTAGE, 0) ?: 0) / 1000.0
        sonuc["saglik"] = when (saglik) {
            BatteryManager.BATTERY_HEALTH_GOOD -> "İyi"
            BatteryManager.BATTERY_HEALTH_OVERHEAT -> "Aşırı sıcak"
            BatteryManager.BATTERY_HEALTH_DEAD -> "Ömrü bitmiş"
            BatteryManager.BATTERY_HEALTH_OVER_VOLTAGE -> "Yüksek voltaj"
            BatteryManager.BATTERY_HEALTH_COLD -> "Soğuk"
            else -> "Bilinmiyor"
        }
    }

    private fun ramOku(sonuc: HashMap<String, Any?>) {
        val yonetici = context.getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
        val bilgi = ActivityManager.MemoryInfo()
        yonetici.getMemoryInfo(bilgi)
        sonuc["ramToplam"] = bilgi.totalMem
        sonuc["ramBos"] = bilgi.availMem
    }

    private fun cpuOku(sonuc: HashMap<String, Any?>) {
        val cekirdek = Runtime.getRuntime().availableProcessors()
        val cpuMs = Process.getElapsedCpuTime()
        val zamanMs = SystemClock.elapsedRealtime()
        val gecenMs = zamanMs - oncekiZamanMs

        // Android 8'den beri /proc/stat kapalı olduğu için toplam CPU okunamaz.
        // Bunun yerine uygulamanın kendi harcadığı CPU süresi ölçülür.
        val yuzde =
            if (gecenMs > 0) (cpuMs - oncekiCpuMs) * 100.0 / (gecenMs * cekirdek) else 0.0
        oncekiCpuMs = cpuMs
        oncekiZamanMs = zamanMs

        sonuc["cpuCekirdek"] = cekirdek
        sonuc["cpuUygulama"] = yuzde.coerceIn(0.0, 100.0)
        sonuc["cpuFrekans"] = ortalamaFrekans(cekirdek)
    }

    /** Çekirdeklerin ortalama frekansı (MHz). Cihaz izin vermezse null döner. */
    private fun ortalamaFrekans(cekirdek: Int): Int? {
        val degerler = ArrayList<Long>()
        for (i in 0 until cekirdek) {
            try {
                val metin =
                    File("/sys/devices/system/cpu/cpu$i/cpufreq/scaling_cur_freq").readText()
                metin.trim().toLongOrNull()?.let { degerler.add(it) }
            } catch (e: Exception) {
                // Emülatörde ve bazı telefonlarda bu dosya yoktur veya okunamaz.
            }
        }
        if (degerler.isEmpty()) return null
        return (degerler.average() / 1000).toInt()
    }
}
