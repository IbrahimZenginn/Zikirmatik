import 'package:flutter/material.dart';

import 'data/zikirmatik_repository.dart';
import 'models/app_settings.dart';
import 'models/dhikr.dart';

class ZikirmatikApp extends StatefulWidget {
  const ZikirmatikApp({super.key, required this.repository});

  final ZikirmatikRepository repository;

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
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF176B57),
            ),
            useMaterial3: true,
          ),
          darkTheme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF62C2A6),
              brightness: Brightness.dark,
            ),
            useMaterial3: true,
          ),
          home: DhikrLibraryPage(repository: widget.repository),
        );
      },
    );
  }
}

class DhikrLibraryPage extends StatefulWidget {
  const DhikrLibraryPage({super.key, required this.repository});

  final ZikirmatikRepository repository;

  @override
  State<DhikrLibraryPage> createState() => _DhikrLibraryPageState();
}

class _DhikrLibraryPageState extends State<DhikrLibraryPage> {
  late Future<List<Dhikr>> _dhikrs = widget.repository.getDhikrs();

  Future<void> _increment(Dhikr dhikr) async {
    await widget.repository.incrementDhikr(dhikr);
    if (mounted) setState(() => _dhikrs = widget.repository.getDhikrs());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Zikirmatik')),
      body: FutureBuilder<List<Dhikr>>(
        future: _dhikrs,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text('Veriler yüklenemedi: ${snapshot.error}'),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: snapshot.data!.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final dhikr = snapshot.data![index];
              return Card(
                child: ListTile(
                  title: Text(dhikr.name),
                  subtitle: Text(
                    '${dhikr.currentCount} / ${dhikr.targetCount}',
                  ),
                  trailing: IconButton.filled(
                    onPressed: () => _increment(dhikr),
                    icon: const Icon(Icons.add),
                    tooltip: 'Bir artır',
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
