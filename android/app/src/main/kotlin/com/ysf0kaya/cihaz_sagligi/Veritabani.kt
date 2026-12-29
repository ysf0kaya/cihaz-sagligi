package com.ysf0kaya.cihaz_sagligi

import android.content.ContentValues
import android.content.Context
import android.database.sqlite.SQLiteDatabase
import android.database.sqlite.SQLiteOpenHelper

/** Ölçümleri ve uyarıları telefonda saklayan SQLite veritabanı. */
class Veritabani(context: Context) :
    SQLiteOpenHelper(context, "cihaz_sagligi.db", null, 1) {

    override fun onCreate(db: SQLiteDatabase) {
        db.execSQL(
            "CREATE TABLE olcumler (zaman INTEGER PRIMARY KEY, sarj INTEGER NOT NULL, " +
                "sicaklik REAL NOT NULL, ram REAL NOT NULL, cpu REAL NOT NULL)"
        )
        db.execSQL(
            "CREATE TABLE uyarilar (id INTEGER PRIMARY KEY AUTOINCREMENT, " +
                "zaman INTEGER NOT NULL, tur TEXT NOT NULL, mesaj TEXT NOT NULL)"
        )
    }

    override fun onUpgrade(db: SQLiteDatabase, eskiSurum: Int, yeniSurum: Int) {
        db.execSQL("DROP TABLE IF EXISTS olcumler")
        db.execSQL("DROP TABLE IF EXISTS uyarilar")
        onCreate(db)
    }

    fun olcumEkle(zaman: Long, sarj: Int, sicaklik: Double, ram: Double, cpu: Double) {
        val satir = ContentValues()
        satir.put("zaman", zaman)
        satir.put("sarj", sarj)
        satir.put("sicaklik", sicaklik)
        satir.put("ram", ram)
        satir.put("cpu", cpu)
        writableDatabase.insertWithOnConflict(
            "olcumler", null, satir, SQLiteDatabase.CONFLICT_REPLACE
        )
    }

    fun olcumleriGetir(baslangic: Long): List<Map<String, Any>> {
        val liste = ArrayList<Map<String, Any>>()
        readableDatabase.rawQuery(
            "SELECT zaman, sarj, sicaklik, ram, cpu FROM olcumler WHERE zaman >= ? ORDER BY zaman",
            arrayOf(baslangic.toString())
        ).use { c ->
            while (c.moveToNext()) {
                liste.add(
                    mapOf(
                        "zaman" to c.getLong(0),
                        "sarj" to c.getInt(1),
                        "sicaklik" to c.getDouble(2),
                        "ram" to c.getDouble(3),
                        "cpu" to c.getDouble(4)
                    )
                )
            }
        }
        return liste
    }

    fun uyariEkle(zaman: Long, tur: String, mesaj: String) {
        val satir = ContentValues()
        satir.put("zaman", zaman)
        satir.put("tur", tur)
        satir.put("mesaj", mesaj)
        writableDatabase.insert("uyarilar", null, satir)
    }

    fun uyarilariGetir(): List<Map<String, Any>> {
        val liste = ArrayList<Map<String, Any>>()
        readableDatabase.rawQuery(
            "SELECT zaman, tur, mesaj FROM uyarilar ORDER BY zaman DESC LIMIT 100", null
        ).use { c ->
            while (c.moveToNext()) {
                liste.add(
                    mapOf(
                        "zaman" to c.getLong(0),
                        "tur" to c.getString(1),
                        "mesaj" to c.getString(2)
                    )
                )
            }
        }
        return liste
    }

    /** Verilen zamandan eski ölçümleri siler; veritabanının büyümesini önler. */
    fun eskileriSil(sinir: Long) {
        writableDatabase.delete("olcumler", "zaman < ?", arrayOf(sinir.toString()))
    }

    fun hepsiniSil() {
        writableDatabase.delete("olcumler", null, null)
        writableDatabase.delete("uyarilar", null, null)
    }
}
