import 'package:flutter/material.dart';

import '../data/zikirmatik_repository.dart';
import 'history_page.dart';
import 'home_counter_page.dart';
import 'library_page.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.repository});

  final ZikirmatikRepository repository;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;
  int _refreshVersion = 0;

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
    ];

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: _selectedIndex, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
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
        ],
      ),
    );
  }
}
