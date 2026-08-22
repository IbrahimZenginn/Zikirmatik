import 'package:flutter/material.dart';

import '../data/zikirmatik_repository.dart';
import '../services/ads_manager.dart';
import '../services/purchase_service.dart';
import '../widgets/ad_banner_slot.dart';
import 'history_page.dart';
import 'home_counter_page.dart';
import 'library_page.dart';
import 'premium_page.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.repository,
    required this.adsManager,
    required this.purchaseService,
    required this.nightMode,
    required this.onNightModeChanged,
  });

  final ZikirmatikRepository repository;
  final AdsManager adsManager;
  final PurchaseService purchaseService;
  final bool nightMode;
  final ValueChanged<bool> onNightModeChanged;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;
  int _refreshVersion = 0;

  @override
  void initState() {
    super.initState();
    widget.purchaseService.addListener(_premiumChanged);
  }

  void _premiumChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.purchaseService.removeListener(_premiumChanged);
    super.dispose();
  }

  void _contentChanged({bool openCounter = false}) {
    setState(() {
      _refreshVersion++;
      if (openCounter) _selectedIndex = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeCounterPage(
        key: ValueKey('home-$_refreshVersion'),
        repository: widget.repository,
        onOpenLibrary: () => setState(() => _selectedIndex = 1),
        nightMode: widget.nightMode,
        onNightModeChanged: widget.onNightModeChanged,
      ),
      LibraryPage(
        key: ValueKey('library-$_refreshVersion'),
        repository: widget.repository,
        onContentChanged: _contentChanged,
        onDhikrSelected: () => _contentChanged(openCounter: true),
      ),
      HistoryPage(
        key: ValueKey('history-$_refreshVersion'),
        repository: widget.repository,
      ),
      PremiumPage(service: widget.purchaseService),
    ];

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: _selectedIndex, children: pages),
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!widget.purchaseService.isPremium)
            AdBannerSlot(adsManager: widget.adsManager),
          NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (index) {
              if (index == _selectedIndex) return;
              setState(() {
                _selectedIndex = index;
                _refreshVersion++;
              });
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.touch_app_outlined),
                selectedIcon: Icon(Icons.touch_app),
                label: 'Sayaç',
              ),
              NavigationDestination(
                icon: Icon(Icons.menu_book_outlined),
                selectedIcon: Icon(Icons.menu_book),
                label: 'Zikirler',
              ),
              NavigationDestination(
                icon: Icon(Icons.insights_outlined),
                selectedIcon: Icon(Icons.insights),
                label: 'Geçmiş',
              ),
              NavigationDestination(
                icon: Icon(Icons.workspace_premium_outlined),
                selectedIcon: Icon(Icons.workspace_premium),
                label: 'Premium',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
