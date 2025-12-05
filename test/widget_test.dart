// File: test/widget_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:project_sia_sekolah/main.dart';
import 'package:project_sia_sekolah/firebase_options.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    // 1. Mock storage untuk SharedPreferences di environment test
    SharedPreferences.setMockInitialValues({});

    // 2. Inisialisasi Firebase seperti di main.dart
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  });

  testWidgets('Aplikasi bisa build tanpa crash', (WidgetTester tester) async {
    // 3. Ambil instance SharedPreferences (mock)
    final prefs = await SharedPreferences.getInstance();

    // 4. Pump MyApp dengan prefs (sesuai constructor baru di main.dart)
    await tester.pumpWidget(MyApp(prefs: prefs));

    // 5. Trigger satu frame
    await tester.pump();

    // 6. Minimal: pastikan MaterialApp muncul (berarti app berhasil ke-build)
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
