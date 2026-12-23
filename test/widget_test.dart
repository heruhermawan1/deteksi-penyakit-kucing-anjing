import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mendeteksi_penyakit_hewan/presentation/screens/home_screen.dart';

void main() {
  testWidgets('HomeScreen renders without crashing',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: HomeScreen(),
      ),
    );
    // Verifikasi bahwa tombol utama tampil
    expect(find.text('PetMed AI'), findsWidgets);
  });
}
