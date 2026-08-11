import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/zikirmatik_repository.dart';
import '../models/dhikr.dart';
import '../widgets/state_views.dart';

class HomeCounterPage extends StatefulWidget {
  const HomeCounterPage({
    super.key,
    required this.repository,
    required this.onOpenLibrary,
  });

  final ZikirmatikRepository repository;
  final VoidCallback onOpenLibrary;

  @override
  State<HomeCounterPage> createState() => _HomeCounterPageState();
}

class _HomeCounterPageState extends State<HomeCounterPage> {
  bool _loading = true;
  Object? _error;
  List<Dhikr> _dhikrs = const [];
  Dhikr? _active;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final dhikrs = await widget.repository.getDhikrs();
      final active = await widget.repository.getActiveDhikr();
      if (!mounted) return;
      setState(() {
        _dhikrs = dhikrs;
        _active = active;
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
    final selected = _dhikrs.firstWhere((item) => item.id == id);
    setState(() => _active = selected);
    try {
      await widget.repository.setActiveDhikr(id);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Zikir seçimi kaydedilemedi.')),
        );
      }
    }
  }

  Future<void> _increment() async {
    final active = _active;
    if (active == null) return;
    final optimistic = active.copyWith(currentCount: active.currentCount + 1);
    setState(() => _active = optimistic);
    try {
      await widget.repository.incrementDhikr(active);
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
    return LayoutBuilder(
      builder: (context, constraints) {
        final diameter = math.min(
          math.min(constraints.maxWidth * .72, constraints.maxHeight * .46),
          300.0,
        );
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight - 52),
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
    );
  }
}
