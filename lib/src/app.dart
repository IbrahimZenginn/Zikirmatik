import 'package:flutter/material.dart';

import 'data/zikirmatik_repository.dart';
import 'models/app_settings.dart';
import 'screens/app_shell.dart';
import 'services/ads_manager.dart';
import 'services/purchase_service.dart';

class ZikirmatikApp extends StatefulWidget {
  const ZikirmatikApp({
    super.key,
    required this.repository,
    required this.adsManager,
    required this.purchaseService,
  });

  final ZikirmatikRepository repository;
  final AdsManager adsManager;
  final PurchaseService purchaseService;

  @override
  State<ZikirmatikApp> createState() => _ZikirmatikAppState();
}

class _ZikirmatikAppState extends State<ZikirmatikApp> {
  late final Future<AppSettings> _settings = widget.repository.getSettings();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AppSettings>(
      future: _settings,
      builder: (context, snapshot) {
        final nightMode = snapshot.data?.nightMode ?? false;
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Zikirmatik',
          themeMode: nightMode ? ThemeMode.dark : ThemeMode.light,
          theme: _theme(Brightness.light, const Color(0xFF176B57)),
          darkTheme: _theme(Brightness.dark, const Color(0xFF62C2A6)),
          home: AppShell(
            repository: widget.repository,
            adsManager: widget.adsManager,
            purchaseService: widget.purchaseService,
          ),
        );
      },
    );
  }

  ThemeData _theme(Brightness brightness, Color seedColor) {
    final colors = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
    );
    return ThemeData(
      colorScheme: colors,
      useMaterial3: true,
      scaffoldBackgroundColor: colors.surface,
      cardTheme: CardThemeData(
        elevation: 0,
        color: colors.surfaceContainerLow,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
