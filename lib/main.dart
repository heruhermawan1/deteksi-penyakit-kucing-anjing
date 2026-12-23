import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'core/di/service_locator.dart';
import 'core/theme/app_theme.dart';
import 'core/constants/app_strings.dart';
import 'data/providers/detection_provider.dart';
import 'presentation/screens/home_screen.dart';

Future<void> main() async {
  // Pastikan Flutter binding siap sebelum operasi async
  WidgetsFlutterBinding.ensureInitialized();

  // Kunci orientasi ke portrait saja (lebih natural untuk kamera)
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Transparansi status bar (edge-to-edge look)
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  // Inisialisasi semua dependensi (service locator / DI)
  await ServiceLocator.initialize();

  runApp(const PetMedApp());
}

class PetMedApp extends StatelessWidget {
  const PetMedApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Sediakan DetectionProvider ke seluruh widget tree
        ChangeNotifierProvider<DetectionProvider>.value(
          value: ServiceLocator.detectionProvider,
        ),
      ],
      child: MaterialApp(
        title: AppStrings.appName,
        debugShowCheckedModeBanner: false,

        // Material Design 3 — tema hijau/biru medis
        theme: AppTheme.lightTheme,

        // Entry point aplikasi
        home: const HomeScreen(),

        // Builder untuk edge-to-edge pada semua layar
        builder: (context, child) {
          return MediaQuery(
            // Nonaktifkan text scaling agar layout tidak rusak di accessibility mode
            data: MediaQuery.of(context).copyWith(
              textScaler: const TextScaler.linear(1.0),
            ),
            child: child!,
          );
        },
      ),
    );
  }
}
