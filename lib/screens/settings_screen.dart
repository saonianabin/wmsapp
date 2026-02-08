import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.themeStyle,
    required this.onThemeChanged,
  });

  final AppThemeStyle themeStyle;
  final ValueChanged<AppThemeStyle> onThemeChanged;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          '外观与偏好',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('主题风格', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                SegmentedButton<AppThemeStyle>(
                  segments: const [
                    ButtonSegment(
                      value: AppThemeStyle.industrial,
                      label: Text('工业风'),
                      icon: Icon(Icons.factory_outlined),
                    ),
                    ButtonSegment(
                      value: AppThemeStyle.modern,
                      label: Text('现代风'),
                      icon: Icon(Icons.auto_awesome_outlined),
                    ),
                  ],
                  selected: {themeStyle},
                  onSelectionChanged: (values) {
                    onThemeChanged(values.first);
                  },
                ),
                const SizedBox(height: 12),
                Text(
                  '工业风更偏沉稳高效，现代风更偏轻量清爽。',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: ListTile(
            leading: const Icon(Icons.language_outlined),
            title: const Text('界面语言'),
            subtitle: const Text('简体中文（中国）'),
            trailing: Text(
              '已启用',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ),
      ],
    );
  }
}
