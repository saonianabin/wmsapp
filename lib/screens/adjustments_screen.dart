import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../models/adjustment.dart';

class AdjustmentsScreen extends StatelessWidget {
  const AdjustmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final adjustments = MockData.adjustments;

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: adjustments.length,
      itemBuilder: (context, index) {
        final adjustment = adjustments[index];
        return _AdjustmentCard(adjustment: adjustment);
      },
    );
  }
}

class _AdjustmentCard extends StatelessWidget {
  const _AdjustmentCard({required this.adjustment});

  final Adjustment adjustment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(adjustment.itemName, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text('调整前：${adjustment.beforeQuantity}'),
            Text('调整后：${adjustment.afterQuantity}'),
            Text('原因：${adjustment.reason}'),
            const SizedBox(height: 8),
            Text('操作人：${adjustment.operatorName}'),
            Text(
              '时间：${adjustment.date.year}年${adjustment.date.month}月${adjustment.date.day}日',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
