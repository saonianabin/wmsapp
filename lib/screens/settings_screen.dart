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
          '系统设置',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 16),
        _buildThemeCard(context),
        const SizedBox(height: 16),
        _buildLanguageCard(context),
        const SizedBox(height: 16),
        _buildAboutCard(context),
      ],
    );
  }

  Widget _buildThemeCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.palette_outlined,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Text(
                  '主题风格',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 16),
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
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageCard(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.language_outlined),
        title: const Text('界面语言'),
        subtitle: const Text('简体中文（中国）'),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.green.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Text(
            '已启用',
            style: TextStyle(
              color: Colors.green,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAboutCard(BuildContext context) {
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('关于 WMS'),
            subtitle: const Text('版本 0.2.0'),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: const Text('功能说明'),
            subtitle: const Text('入库、出库、库存管理、审核流程'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showFeatureDialog(context),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.qr_code_scanner),
            title: const Text('扫码模式'),
            subtitle: const Text('当前使用模拟扫码（弹窗输入）'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showScanModeDialog(context),
          ),
        ],
      ),
    );
  }

  void _showFeatureDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('功能说明'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('📦 入库管理', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text('• 采购收货列表（搜索/状态过滤）\n• 单据明细查看与编辑\n• 扫码收货与货位绑定\n• 审核通过增加库存\n• 审核拒绝填写原因'),
              SizedBox(height: 16),
              Text('📤 出库管理', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text('• 出库列表（待拣货/待发货）\n• 明细查看与实发数量编辑\n• 扫码拣货\n• 审核通过扣减库存\n• 审核拒绝释放冻结库存'),
              SizedBox(height: 16),
              Text('📊 库存管理', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text('• 产品库存概览\n• 名称/SKU/编码搜索\n• 扫码定位库存\n• 现有/冻结/可用库存展示\n• 货位分布查看'),
              SizedBox(height: 16),
              Text('📈 看板统计', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text('• SKU数量统计\n• 低库存告警\n• 今日入库/出库统计\n• 待处理任务\n• 最近动态流水'),
            ],
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }

  void _showScanModeDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('扫码模式'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('当前使用模拟扫码模式'),
            SizedBox(height: 12),
            Text('模拟扫码通过弹窗让用户输入条码/二维码，适用于：'),
            SizedBox(height: 8),
            Text('• 开发和测试环境\n• 没有扫码硬件的设备\n• 快速演示和验证'),
            SizedBox(height: 12),
            Text(
              '生产环境可接入摄像头扫码或蓝牙扫码枪。',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }
}
