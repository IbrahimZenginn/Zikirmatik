import 'package:flutter/material.dart';

import '../data/zikirmatik_repository.dart';
import '../models/dhikr.dart';
import '../models/period_summary.dart';
import '../widgets/state_views.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key, required this.repository});

  final ZikirmatikRepository repository;

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  HistoryPeriod _period = HistoryPeriod.daily;
  int? _dhikrId;
  bool _loading = true;
  Object? _error;
  List<Dhikr> _dhikrs = const [];
  List<PeriodSummary> _summary = const [];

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
      final summary = await widget.repository.getPeriodSummary(
        _period,
        dhikrId: _dhikrId,
      );
      if (!mounted) return;
      setState(() {
        _dhikrs = dhikrs;
        _summary = summary;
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

  String get _periodLabel => switch (_period) {
    HistoryPeriod.daily => 'Bugün',
    HistoryPeriod.weekly => 'Bu hafta',
    HistoryPeriod.monthly => 'Bu ay',
    HistoryPeriod.yearly => 'Bu yıl',
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Geçmiş')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SegmentedButton<HistoryPeriod>(
                      segments: const [
                        ButtonSegment(
                          value: HistoryPeriod.daily,
                          label: Text('Günlük'),
                        ),
                        ButtonSegment(
                          value: HistoryPeriod.weekly,
                          label: Text('Haftalık'),
                        ),
                        ButtonSegment(
                          value: HistoryPeriod.monthly,
                          label: Text('Aylık'),
                        ),
                        ButtonSegment(
                          value: HistoryPeriod.yearly,
                          label: Text('Yıllık'),
                        ),
                      ],
                      selected: {_period},
                      onSelectionChanged: (selection) {
                        setState(() => _period = selection.single);
                        _load();
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int?>(
                  value: _dhikrId,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Zikir filtresi',
                  ),
                  items: [
                    const DropdownMenuItem<int?>(
                      value: null,
                      child: Text('Tüm zikirler'),
                    ),
                    ..._dhikrs.map(
                      (item) => DropdownMenuItem<int?>(
                        value: item.id,
                        child: Text(item.name, overflow: TextOverflow.ellipsis),
                      ),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() => _dhikrId = value);
                    _load();
                  },
                ),
              ],
            ),
          ),
          Expanded(child: _body()),
        ],
      ),
    );
  }

  Widget _body() {
    if (_loading) return const LoadingView(label: 'Geçmiş yükleniyor');
    if (_error != null) return ErrorStateView(onRetry: _load);
    if (_summary.isEmpty) {
      return EmptyStateView(
        title: '$_periodLabel için kayıt yok',
        message: 'Ana sayaçtan zikir çektikçe kayıtların burada görünecek.',
      );
    }
    final total = _summary.fold<int>(0, (sum, item) => sum + item.count);
    final now = DateTime.now();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text(
                  _periodLabel,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 4),
                Semantics(
                  liveRegion: true,
                  label: '$_periodLabel toplam $total zikir',
                  child: Text(
                    '$total',
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Text('toplam zikir'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        ..._summary.map((item) {
          final target = targetForPeriod(item.dhikr, _period, now);
          final progress = (item.count / target).clamp(0.0, 1.0);
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.dhikr.name,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        Text(
                          '${item.count} / $target',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(8),
                      semanticsLabel:
                          '${item.dhikr.name}: ${item.count}, dönem hedefi $target',
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
