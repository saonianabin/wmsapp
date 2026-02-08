import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'screens/adjustments_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/inventory_list_screen.dart';
import 'screens/movements_screen.dart';
import 'screens/settings_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const WmsApp());
}

class WmsApp extends StatefulWidget {
  const WmsApp({super.key});

  @override
  State<WmsApp> createState() => _WmsAppState();
}

class _WmsAppState extends State<WmsApp> {
  AppThemeStyle _themeStyle = AppThemeStyle.industrial;
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const DashboardScreen(),
      const InventoryListScreen(),
      const MovementsScreen(),
      const AdjustmentsScreen(),
      SettingsScreen(
        themeStyle: _themeStyle,
        onThemeChanged: (style) {
          setState(() {
            _themeStyle = style;
          });
        },
      ),
    ];

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: const Locale('zh', 'CN'),
      supportedLocales: const [Locale('zh', 'CN')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: _themeStyle == AppThemeStyle.industrial
          ? AppTheme.industrialTheme()
          : AppTheme.modernTheme(),
      home: Scaffold(
        appBar: AppBar(
          title: Text(_titleForIndex(_currentIndex)),
        ),
        body: IndexedStack(
          index: _currentIndex,
          children: pages,
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard),
              label: '看板',
            ),
            NavigationDestination(
              icon: Icon(Icons.inventory_2_outlined),
              selectedIcon: Icon(Icons.inventory_2),
              label: '库存',
            ),
            NavigationDestination(
              icon: Icon(Icons.swap_horiz_outlined),
              selectedIcon: Icon(Icons.swap_horiz),
              label: '出入库',
            ),
            NavigationDestination(
              icon: Icon(Icons.tune_outlined),
              selectedIcon: Icon(Icons.tune),
              label: '调整',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings),
              label: '设置',
            ),
          ],
        ),
      ),
    );
  }

  String _titleForIndex(int index) {
    switch (index) {
      case 0:
        return '仓库看板';
      case 1:
        return '库存列表';
      case 2:
        return '出入库记录';
      case 3:
        return '库存调整';
      case 4:
        return '系统设置';
      default:
        return '仓库管理';
    }
  }
}
