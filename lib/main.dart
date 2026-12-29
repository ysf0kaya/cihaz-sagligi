import 'package:flutter/material.dart';

import 'screens/ana_ekran.dart';
import 'screens/ayarlar_ekrani.dart';
import 'screens/gecmis_ekrani.dart';
import 'screens/uyarilar_ekrani.dart';
import 'services/cihaz_servisi.dart';
import 'services/takip_yoneticisi.dart';

void main() {
  runApp(const CihazSagligiUygulamasi());
}

class CihazSagligiUygulamasi extends StatelessWidget {
  const CihazSagligiUygulamasi({super.key});

  ThemeData _tema(Brightness parlaklik) => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: parlaklik,
        ),
      );

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cihaz Sağlığı',
      debugShowCheckedModeBanner: false,
      theme: _tema(Brightness.light),
      darkTheme: _tema(Brightness.dark),
      home: const AnaIskelet(),
    );
  }
}

/// Alt menüyü ve seçili ekranı gösterir.
class AnaIskelet extends StatefulWidget {
  const AnaIskelet({super.key});

  @override
  State<AnaIskelet> createState() => _AnaIskeletState();
}

class _AnaIskeletState extends State<AnaIskelet> {
  final _yonetici = TakipYoneticisi(CihazServisi());
  int _secili = 0;

  static const _basliklar = ['Cihaz Sağlığı', 'Geçmiş', 'Uyarılar', 'Ayarlar'];

  @override
  void initState() {
    super.initState();
    _yonetici.baslat();
  }

  @override
  void dispose() {
    _yonetici.dispose();
    super.dispose();
  }

  Widget _ekran() {
    switch (_secili) {
      case 1:
        return GecmisEkrani(yonetici: _yonetici);
      case 2:
        return UyarilarEkrani(yonetici: _yonetici);
      case 3:
        return AyarlarEkrani(yonetici: _yonetici);
      default:
        return AnaEkran(yonetici: _yonetici);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_basliklar[_secili])),
      body: SafeArea(child: _ekran()),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _secili,
        onDestinationSelected: (i) => setState(() => _secili = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.monitor_heart), label: 'Durum'),
          NavigationDestination(icon: Icon(Icons.show_chart), label: 'Geçmiş'),
          NavigationDestination(
              icon: Icon(Icons.notifications), label: 'Uyarılar'),
          NavigationDestination(icon: Icon(Icons.settings), label: 'Ayarlar'),
        ],
      ),
    );
  }
}
