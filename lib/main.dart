import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'providers/app_state.dart';
import 'services/storage_service.dart';
import 'services/sound_service.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  final prefs = await SharedPreferences.getInstance();
  final storage = StorageService(prefs);

  // Ses servisini başlat
  await SoundService().init();

  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(storage),
      child: const ZikirmatikPlusApp(),
    ),
  );
}

class ZikirmatikPlusApp extends StatelessWidget {
  const ZikirmatikPlusApp({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    // Update system UI overlay style based on theme
    SystemChrome.setSystemUIOverlayStyle(
      appState.isDarkMode
          ? SystemUiOverlayStyle.light.copyWith(
              statusBarColor: Colors.transparent,
              systemNavigationBarColor: const Color(0xFF121218),
            )
          : SystemUiOverlayStyle.dark.copyWith(
              statusBarColor: Colors.transparent,
              systemNavigationBarColor: const Color(0xFFF8F9FA),
            ),
    );

    return MaterialApp(
      title: 'Zikirmatik Plus',
      debugShowCheckedModeBanner: false,
      theme: appState.currentTheme,
      home: const HomeScreen(),
    );
  }
}
