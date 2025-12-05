import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart'; // 1. Import ini
import 'firebase_options.dart';
import 'utils/theme.dart';

// Import Providers
import 'providers/auth_provider.dart';
import 'providers/data_provider.dart';
import 'providers/settings_provider.dart';

import 'services/notification_service.dart';

// Screens
import 'screens/auth/login_screen.dart';
import 'screens/admin/admin_dashboard.dart';
import 'screens/guru/guru_dashboard.dart';
import 'screens/siswa/siswa_dashboard.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await NotificationService().init();

  // 2. LOAD SETTING DULUAN DI SINI (AWAIT)
  // Ini memastikan data sudah siap 100% sebelum UI digambar
  final prefs = await SharedPreferences.getInstance();

  runApp(MyApp(prefs: prefs)); // Kirim ke MyApp
}

class MyApp extends StatelessWidget {
  final SharedPreferences prefs; // Terima variable prefs

  const MyApp({super.key, required this.prefs});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => DataProvider()),

        // 3. Masukkan 'prefs' ke Provider
        // Karena prefs sudah di-load di main, SettingsProvider langsung punya data yang benar
        ChangeNotifierProvider(create: (_) => SettingsProvider(prefs)),
      ],
      child: MaterialApp(
        title: 'School Information System',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        home: const AuthWrapper(),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (auth.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (!auth.isLoggedIn || auth.user == null) {
      return const LoginScreen();
    }

    switch (auth.user!.role) {
      case 'admin':
        return const AdminDashboardScreen();
      case 'guru':
        return const GuruDashboard();
      case 'siswa':
        return const SiswaDashboard();
      default:
        return const LoginScreen();
    }
  }
}
