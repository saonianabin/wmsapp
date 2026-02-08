import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../models/warehouse_item.dart';
import 'inventory_detail_screen.dart';

class InventoryListScreen extends StatelessWidget {
  const InventoryListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final items = MockData.items;

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return _InventoryCard(item: item);
      },
    );
  }
}

class _InventoryCard extends StatelessWidget {
  const _InventoryCard({required this.item});

  final WarehouseItem item;

  @override
  Widget build(BuildContext context) {
    final isLow = item.quantity < item.minQuantity;
    final theme = Theme.of(context);

    return Card(
      child: ListTile(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => InventoryDetailScreen(item: item),
            ),
          );
        },
        title: Text(item.name),
        subtitle: Text('${item.location} · ${item.category}'),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text('${item.quantity} ${item.unit}', style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              isLow ? '低于安全库存' : '库存正常',
              style: theme.textTheme.bodySmall?.copyWith(
                color: isLow ? theme.colorScheme.error : theme.colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
