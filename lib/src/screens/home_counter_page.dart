import 'dart:math' as math;
import 'dart:io';

import 'package:flutter/material.dart';

import '../data/zikirmatik_repository.dart';
import '../models/dhikr.dart';
import '../models/period_summary.dart';
import '../services/lock_screen_counter_service.dart';
import '../widgets/state_views.dart';

class HomeCounterPage extends StatefulWidget {
  const HomeCounterPage({
    super.key,
    required this.repository,
    required this.onOpenLibrary,
    required this.nightMode,
    required this.onNightModeChanged,
  });

  final ZikirmatikRepository repository;
  final VoidCallback onOpenLibrary;
  final bool nightMode;
  final ValueChanged<bool> onNightModeChanged;

  @override
  State<HomeCounterPage> createState() => _HomeCounterPageState();
}

class _HomeCounterPageState extends State<HomeCounterPage>
    with WidgetsBindingObserver {
  bool _loading = true;
  Object? _error;
  List<Dhikr> _dhikrs = const [];
  Dhikr? _active;
  Map<int, int> _dailyCounts = const {};
  late DateTime _loadedDay;
  final _lockCounter = const LockScreenCounterService();
  bool _lockCounterActive = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadedDay = _today();
    _load();
    _loadLockCounter();
  }

  Future<void> _loadLockCounter() async {
    if (!Platform.isAndroid) return;
    try {
      final active = await _lockCounter.isActive();
      if (mounted) setState(() => _lockCounterActive = active);
    } catch (_) {}
  }

  DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _load();
      _loadLockCounter();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final dhikrs = await widget.repository.getDhikrs();
      final active = await widget.repository.getActiveDhikr();
      final daily = await widget.repository.getPeriodSummary(
        HistoryPeriod.daily,
      );
      final dailyCounts = {for (final item in daily) item.dhikr.id: item.count};
      if (!mounted) return;
      setState(() {
        _dhikrs = dhikrs;
        _dailyCounts = dailyCounts;
        _active = active?.copyWith(currentCount: dailyCounts[active.id] ?? 0);
        _loadedDay = _today();
        _loading = false;
      });
    } catch (error) {
      if (mounted) {
        setState(() {
          _error = error;
          _loading = false;
        });
      }
    }
  }

  Future<void> _select(int? id) async {
    if (id == null) return;
    final selected = _dhikrs
        .firstWhere((item) => item.id == id)
        .copyWith(currentCount: _dailyCounts[id] ?? 0);
    setState(() => _active = selected);
    try {
      await widget.repository.setActiveDhikr(id);
      await _refreshLockCounter();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Zikir seçimi kaydedilemedi.')),
        );
      }
    }
  }

  Future<void> _increment() async {
    if (_today() != _loadedDay) {
      await _load();
    }
    final active = _active;
    if (active == null) return;
    final optimistic = active.copyWith(currentCount: active.currentCount + 1);
    setState(() => _active = optimistic);
    _dailyCounts = {..._dailyCounts, active.id: optimistic.currentCount};
    try {
      await widget.repository.incrementDhikr(active);
      await _refreshLockCounter();
    } catch (_) {
      if (mounted) {
        await _load();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sayaç kaydedilemedi. Tekrar dene.')),
        );
      }
    }
  }

  Future<void> _refreshLockCounter() async {
    if (!Platform.isAndroid || !_lockCounterActive) return;
    try {
      await _lockCounter.refresh();
    } catch (_) {}
  }

  Future<void> _toggleLockCounter() async {
    try {
      final enabled = !_lockCounterActive;
      final changed = enabled
          ? await _lockCounter.activate()
          : await _lockCounter.deactivate().then((_) => true);
      if (!mounted) return;
      setState(() => _lockCounterActive = enabled && changed);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            enabled && changed
                ? 'Kilit ekranı sayacı etkinleştirildi.'
                : enabled
                ? 'Bildirim izni olmadan kilit ekranı sayacı açılamaz.'
                : 'Kilit ekranı sayacı kapatıldı.',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kilit ekranı sayacı değiştirilemedi.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const LoadingView(label: 'Sayaç yükleniyor');
    if (_error != null) return ErrorStateView(onRetry: _load);
    if (_active == null) {
      return EmptyStateView(
        title: 'Henüz zikir yok',
        message: 'Sayaca başlamak için zikir kütüphanesinden bir zikir ekle.',
        action: FilledButton(
          onPressed: widget.onOpenLibrary,
          child: const Text('Zikir ekle'),
        ),
      );
    }

    final active = _active!;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Zikirmatik'),
        actions: [
          if (Platform.isAndroid)
            IconButton(
              tooltip: _lockCounterActive
                  ? 'Kilit ekranı sayacını kapat'
                  : 'Kilit ekranı sayacını aç',
              onPressed: _toggleLockCounter,
              icon: Icon(
                _lockCounterActive
                    ? Icons.notifications_active
                    : Icons.notifications_outlined,
              ),
            ),
          IconButton(
            tooltip: widget.nightMode ? 'Açık temaya geç' : 'Koyu temaya geç',
            onPressed: () => widget.onNightModeChanged(!widget.nightMode),
            icon: Icon(widget.nightMode ? Icons.light_mode : Icons.dark_mode),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final diameter = math.min(
            math.min(constraints.maxWidth * .72, constraints.maxHeight * .46),
            300.0,
          );
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - 52,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    children: [
                      Text(
                        'Bugünkü zikrin',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<int>(
                        value: active.id,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Aktif zikir',
                        ),
                        items: _dhikrs
                            .map(
                              (dhikr) => DropdownMenuItem(
                                value: dhikr.id,
                                child: Text(
                                  dhikr.name,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: _select,
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 28),
                    child: Semantics(
                      button: true,
                      liveRegion: true,
                      label:
                          '${active.name} sayacı. Mevcut sayı ${active.currentCount}. Bir artırmak için dokun.',
                      child: SizedBox.square(
                        dimension: diameter,
                        child: Material(
                          color: Theme.of(context).colorScheme.primary,
                          shape: const CircleBorder(),
                          elevation: 8,
                          shadowColor: Theme.of(
                            context,
                          ).colorScheme.primary.withValues(alpha: .35),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: _increment,
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  FittedBox(
                                    child: Text(
                                      '${active.currentCount}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .displayLarge
                                          ?.copyWith(
                                            color: Theme.of(
                                              context,
                                            ).colorScheme.onPrimary,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Hedef ${active.targetCount}',
                                    style: TextStyle(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onPrimary
                                          .withValues(alpha: .85),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Column(
                    children: [
                      Text(
                        active.name,
                        style: Theme.of(context).textTheme.headlineSmall,
                        textAlign: TextAlign.center,
                      ),
                      if (active.arabicText.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          active.arabicText,
                          style: Theme.of(context).textTheme.titleLarge,
                          textAlign: TextAlign.center,
                          textDirection: TextDirection.rtl,
                        ),
                      ],
                      const SizedBox(height: 8),
                      const Text(
                        'Saymak için büyük düğmeye dokun',
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
