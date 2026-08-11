import 'package:flutter/material.dart';

import '../data/zikirmatik_repository.dart';
import '../models/category.dart';
import '../models/dhikr.dart';
import '../models/period_summary.dart';
import '../widgets/state_views.dart';
import 'new_dhikr_sheet.dart';

class LibraryPage extends StatefulWidget {
  const LibraryPage({
    super.key,
    required this.repository,
    required this.onContentChanged,
    required this.onDhikrSelected,
  });

  final ZikirmatikRepository repository;
  final VoidCallback onContentChanged;
  final VoidCallback onDhikrSelected;

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  bool _loading = true;
  Object? _error;
  List<Dhikr> _dhikrs = const [];
  List<ZikirCategory> _categories = const [];
  Map<int, int> _dailyCounts = const {};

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
      final results = await Future.wait([
        widget.repository.getDhikrs(),
        widget.repository.getCategories(),
        widget.repository.getPeriodSummary(HistoryPeriod.daily),
      ]);
      if (!mounted) return;
      setState(() {
        _dhikrs = results[0] as List<Dhikr>;
        _categories = results[1] as List<ZikirCategory>;
        _dailyCounts = {
          for (final item in results[2] as List<PeriodSummary>)
            item.dhikr.id: item.count,
        };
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

  Future<void> _addDhikr() async {
    final created = await showModalBottomSheet<Dhikr>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) =>
          NewDhikrSheet(repository: widget.repository, categories: _categories),
    );
    if (created == null || !mounted) return;
    await widget.repository.setActiveDhikr(created.id);
    await _load();
    widget.onContentChanged();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${created.name} eklendi ve aktif zikir seçildi.'),
        ),
      );
    }
  }

  Future<void> _select(Dhikr dhikr) async {
    try {
      await widget.repository.setActiveDhikr(dhikr.id);
      widget.onDhikrSelected();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${dhikr.name} sayaca taşındı.')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Zikir seçilemedi. Tekrar dene.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Zikirler'),
        actions: [
          IconButton(
            onPressed: _addDhikr,
            icon: const Icon(Icons.add),
            tooltip: 'Yeni zikir ekle',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addDhikr,
        icon: const Icon(Icons.add),
        label: const Text('Zikir ekle'),
      ),
      body: _body(),
    );
  }

  Widget _body() {
    if (_loading) return const LoadingView(label: 'Zikirler yükleniyor');
    if (_error != null) return ErrorStateView(onRetry: _load);
    if (_dhikrs.isEmpty) {
      return EmptyStateView(
        title: 'Kütüphane boş',
        message: 'İlk zikrini ekleyerek saymaya başlayabilirsin.',
        action: FilledButton.icon(
          onPressed: _addDhikr,
          icon: const Icon(Icons.add),
          label: const Text('Zikir ekle'),
        ),
      );
    }
    final names = {
      for (final category in _categories) category.id: category.name,
    };
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      itemCount: _dhikrs.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final dhikr = _dhikrs[index];
        final dailyCount = _dailyCounts[dhikr.id] ?? 0;
        return Card(
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 8,
            ),
            title: Text(dhikr.name),
            subtitle: Text(
              '${names[dhikr.categoryId] ?? 'Diğer'} · '
              'Bugün $dailyCount / Hedef ${dhikr.targetCount}',
            ),
            trailing: const Icon(Icons.arrow_forward_rounded),
            onTap: () => _select(dhikr),
          ),
        );
      },
    );
  }
}
