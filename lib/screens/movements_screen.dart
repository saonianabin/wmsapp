import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../models/movement.dart';

class MovementsScreen extends StatelessWidget {
  const MovementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final movements = MockData.movements;

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: movements.length,
      itemBuilder: (context, index) {
        final movement = movements[index];
        return _MovementCard(movement: movement);
      },
    );
  }
}

class _MovementCard extends StatelessWidget {
  const _MovementCard({required this.movement});

  final Movement movement;

  @override
  Widget build(BuildContext context) {
    final isInbound = movement.type == MovementType.inbound;
    final theme = Theme.of(context);
    final label = isInbound ? '入库' : '出库';
    final color = isInbound ? theme.colorScheme.primary : theme.colorScheme.error;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(movement.itemName, style: theme.textTheme.titleMedium),
                Chip(
                  label: Text(label),
                  backgroundColor: color.withOpacity(0.1),
                  labelStyle: TextStyle(color: color, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('数量：${movement.quantity}'),
            Text('仓库：${movement.warehouse}'),
            Text('操作人：${movement.operatorName}'),
            Text('备注：${movement.note}'),
            const SizedBox(height: 8),
            Text(
              '时间：${movement.date.year}年${movement.date.month}月${movement.date.day}日 ${movement.date.hour.toString().padLeft(2, '0')}:${movement.date.minute.toString().padLeft(2, '0')}',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
