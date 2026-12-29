import 'package:cihaz_sagligi/widgets/metrik_karti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('MetrikKarti başlığı, değeri ve detayları gösterir',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: MetrikKarti(
            ikon: Icons.memory,
            baslik: 'RAM',
            deger: '%42',
            oran: 0.42,
            renk: Colors.blue,
            detaylar: {'Boş': '1.2 GB'},
          ),
        ),
      ),
    );
    expect(find.text('RAM'), findsOneWidget);
    expect(find.text('%42'), findsOneWidget);
    expect(find.text('1.2 GB'), findsOneWidget);
  });
}
