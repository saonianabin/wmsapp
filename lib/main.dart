import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'providers/wms_provider.dart';
import 'screens/dashboard_screen.dart';
import 'screens/inbound_list_screen.dart';
import 'screens/inventory_list_screen.dart';
import 'screens/outbound_list_screen.dart';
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
    return ChangeNotifierProvider(
      create: (_) => WmsProvider()..initializeData(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'WMS 仓库管理',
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
            centerTitle: true,
          ),
          body: IndexedStack(
            index: _currentIndex,
            children: [
              const DashboardScreen(),
              const InventoryListScreen(),
              const InboundListScreen(),
              const OutboundListScreen(),
              SettingsScreen(
                themeStyle: _themeStyle,
                onThemeChanged: (style) {
                  setState(() {
                    _themeStyle = style;
                  });
                },
              ),
            ],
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
                icon: Icon(Icons.input_outlined),
                selectedIcon: Icon(Icons.input),
                label: '入库',
              ),
              NavigationDestination(
                icon: Icon(Icons.output_outlined),
                selectedIcon: Icon(Icons.output),
                label: '出库',
              ),
              NavigationDestination(
                icon: Icon(Icons.settings_outlined),
                selectedIcon: Icon(Icons.settings),
                label: '设置',
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _titleForIndex(int index) {
    switch (index) {
      case 0:
        return '仓库看板';
      case 1:
        return '库存管理';
      case 2:
        return '入库管理';
      case 3:
        return '出库管理';
      case 4:
        return '系统设置';
      default:
        return 'WMS 仓库管理';
    }
  }
}
