import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../models/movement.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final items = MockData.items;
    final movements = MockData.movements;
    final lowStock = items.where((item) => item.quantity < item.minQuantity).length;
    final inbound = movements.where((m) => m.type == MovementType.inbound).length;
    final outbound = movements.where((m) => m.type == MovementType.outbound).length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          '仓储概览',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 12),
        Wrap(
          runSpacing: 12,
          spacing: 12,
          children: [
            _SummaryCard(
              title: 'SKU 数量',
              value: items.length.toString(),
              icon: Icons.inventory_2_outlined,
            ),
            _SummaryCard(
              title: '低于安全库存',
              value: lowStock.toString(),
              icon: Icons.warning_amber_rounded,
            ),
            _SummaryCard(
              title: '今日入库',
              value: inbound.toString(),
              icon: Icons.download_rounded,
            ),
            _SummaryCard(
              title: '今日出库',
              value: outbound.toString(),
              icon: Icons.upload_rounded,
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          '最近动态',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        ...movements.take(3).map(
              (movement) => _MovementTile(movement: movement),
            ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  final String title;
  final String value;
  final IconData icon;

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
              Icon(icon, size: 28, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 12),
              Text(
                value,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 4),
              Text(title, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }
}

class _MovementTile extends StatelessWidget {
  const _MovementTile({required this.movement});

  final Movement movement;

  @override
  Widget build(BuildContext context) {
    final isInbound = movement.type == MovementType.inbound;
    final color = isInbound
        ? Theme.of(context).colorScheme.primary
        : Theme.of(context).colorScheme.error;
    final label = isInbound ? '入库' : '出库';

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          foregroundColor: color,
          child: Icon(isInbound ? Icons.call_received : Icons.call_made),
        ),
        title: Text(movement.itemName),
        subtitle: Text('${movement.operatorName} · ${movement.note}'),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text('$label ${movement.quantity}'),
            Text(
              '${movement.date.month}月${movement.date.day}日',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
