import 'package:flutter/material.dart';

import '../models/warehouse_item.dart';

class InventoryDetailScreen extends StatelessWidget {
  const InventoryDetailScreen({super.key, required this.item});

  final WarehouseItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('库存详情'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name, style: theme.textTheme.titleLarge),
                  const SizedBox(height: 6),
                  Text('SKU：${item.id}', style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 6),
                  Text('分类：${item.category}', style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _InfoTile(label: '库位', value: item.location),
          _InfoTile(label: '当前库存', value: '${item.quantity} ${item.unit}'),
          _InfoTile(label: '安全库存', value: '${item.minQuantity} ${item.unit}'),
          _InfoTile(label: '条码', value: item.barcode),
          _InfoTile(label: '供应商', value: item.supplier),
          _InfoTile(
            label: '最近更新时间',
            value: '${item.lastUpdated.year}年${item.lastUpdated.month}月${item.lastUpdated.day}日',
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('操作建议', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(
                    item.quantity < item.minQuantity
                        ? '当前库存低于安全库存，建议尽快补货。'
                        : '库存状态良好，可按计划领用。',
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: Theme.of(context).textTheme.bodyMedium),
            Text(value, style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
      ),
    );
  }
}
