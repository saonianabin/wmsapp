import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/inventory_flow.dart';
import '../providers/wms_provider.dart';
import '../widgets/status_badge.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<WmsProvider>(
      builder: (context, provider, child) {
        final stats = provider.getDashboardStats();

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              '仓储看板',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            _buildStatsGrid(stats),
            const SizedBox(height: 24),
            _buildPendingSection(stats),
            const SizedBox(height: 24),
            _buildRecentFlowsSection(provider),
          ],
        );
      },
    );
  }

  Widget _buildStatsGrid(Map<String, dynamic> stats) {
    final items = [
      _StatItem(
        title: 'SKU 数量',
        value: stats['totalSku'].toString(),
        icon: Icons.inventory_2_outlined,
        color: Colors.blue,
      ),
      _StatItem(
        title: '低库存告警',
        value: stats['lowStockCount'].toString(),
        icon: Icons.warning_amber_rounded,
        color: Colors.orange,
      ),
      _StatItem(
        title: '今日入库',
        value: stats['todayInbound'].toString(),
        icon: Icons.download_rounded,
        color: Colors.green,
      ),
      _StatItem(
        title: '今日出库',
        value: stats['todayOutbound'].toString(),
        icon: Icons.upload_rounded,
        color: Colors.red,
      ),
    ];

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: items.map((item) => _StatCard(item: item)).toList(),
    );
  }

  Widget _buildPendingSection(Map<String, dynamic> stats) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '待处理任务',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildPendingCard(
                    '待收货',
                    stats['pendingInbound'].toString(),
                    Icons.input,
                    Colors.blue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildPendingCard(
                    '待拣货',
                    stats['pendingOutbound'].toString(),
                    Icons.output,
                    Colors.orange,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPendingCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentFlowsSection(WmsProvider provider) {
    final flows = provider.inventoryFlows.take(5).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '最近动态',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    // 可以导航到完整的流水页面
                  },
                  child: const Text('查看全部'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (flows.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    '暂无动态',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              )
            else
              ...flows.map((flow) => _FlowListTile(flow: flow)),
          ],
        ),
      ),
    );
  }
}

class _StatItem {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  _StatItem({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.item});

  final _StatItem item;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: (MediaQuery.of(context).size.width - 44) / 2,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: item.color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  item.icon,
                  size: 24,
                  color: item.color,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                item.value,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                item.title,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FlowListTile extends StatelessWidget {
  const _FlowListTile({required this.flow});

  final InventoryFlow flow;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: flow.flowType.color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: flow.flowType.color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              flow.flowType.icon,
              color: flow.flowType.color,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  flow.productName,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  flow.note ?? flow.flowType.displayName,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${flow.flowType == FlowType.outbound || flow.flowType == FlowType.freeze ? '-' : '+'}${flow.quantity}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: flow.flowType.color,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${flow.createdAt.month}/${flow.createdAt.day}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
