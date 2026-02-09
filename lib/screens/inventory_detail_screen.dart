import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/inventory_record.dart';
import '../models/inventory_flow.dart';
import '../models/product.dart';
import '../providers/wms_provider.dart';
import '../widgets/scan_dialog.dart';
import '../widgets/status_badge.dart';

class InventoryDetailScreen extends StatelessWidget {
  const InventoryDetailScreen({
    super.key,
    required this.product,
  });

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('库存详情'),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            onPressed: () => _onScan(context),
          ),
        ],
      ),
      body: Consumer<WmsProvider>(
        builder: (context, provider, child) {
          final currentQty = provider.getCurrentQuantity(product.id);
          final frozenQty = provider.getFrozenQuantity(product.id);
          final availableQty = provider.getAvailableQuantity(product.id);
          final records = provider.getProductInventory(product.id);
          final flows = provider.inventoryFlows
              .where((f) => f.productId == product.id)
              .toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildProductInfo(),
              const SizedBox(height: 16),
              _buildInventoryStats(currentQty, frozenQty, availableQty),
              const SizedBox(height: 16),
              _buildLocationDistribution(records),
              const SizedBox(height: 16),
              _buildRecentFlows(flows),
            ],
          );
        },
      ),
    );
  }

  Widget _buildProductInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.image_outlined,
                    size: 40,
                    color: Colors.grey[400],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        product.sku,
                        style: TextStyle(
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          product.category,
                          style: TextStyle(
                            color: Colors.blue[700],
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            _buildInfoRow('规格', product.spec),
            const SizedBox(height: 8),
            _buildInfoRow('单位', product.unit),
            const SizedBox(height: 8),
            _buildInfoRow('供应商', product.supplier),
            const SizedBox(height: 8),
            _buildInfoRow('条码', product.barcode),
          ],
        ),
      ),
    );
  }

  Widget _buildInventoryStats(int currentQty, int frozenQty, int availableQty) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '库存概览',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard('现有库存', currentQty.toString(), Icons.warehouse),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard('冻结库存', frozenQty.toString(), Icons.lock_outline),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard('可用库存', availableQty.toString(), Icons.check_circle_outline, isHighlight: true),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, {bool isHighlight = false}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isHighlight ? Colors.blue.withOpacity(0.1) : Colors.grey.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: isHighlight ? Colors.blue : Colors.grey[600],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isHighlight ? Colors.blue : null,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationDistribution(List<InventoryRecord> records) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '货位分布',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            if (records.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    '暂无库存记录',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              )
            else
              ...records.map((record) => _buildLocationItem(record)),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationItem(InventoryRecord record) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(Icons.location_on_outlined, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.location,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 4),
                Text(
                  '现有: ${record.quantity} | 冻结: ${record.frozenQuantity} | 可用: ${record.availableQuantity}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentFlows(List<InventoryFlow> flows) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '最近流水',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            if (flows.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    '暂无流水记录',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              )
            else
              ...flows.take(5).map((flow) => _buildFlowItem(flow)),
          ],
        ),
      ),
    );
  }

  Widget _buildFlowItem(InventoryFlow flow) {
    final isPositive = flow.flowType == FlowType.inbound || flow.flowType == FlowType.unfreeze;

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
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    StatusBadge.flow(type: flow.flowType),
                    const SizedBox(width: 8),
                    Text(
                      flow.location,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${isPositive ? '+' : '-'}${flow.quantity} · ${flow.beforeQty} → ${flow.afterQty}',
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                if (flow.note != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    flow.note!,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${flow.createdAt.month}/${flow.createdAt.day}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                flow.operatorName,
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

  Widget _buildInfoRow(String label, String value) {
    return Row(
      children: [
        SizedBox(
          width: 80,
          child: Text(
            label,
            style: TextStyle(color: Colors.grey[600]),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }

  Future<void> _onScan(BuildContext context) async {
    final barcode = await ScanDialog.show(
      context,
      title: '扫描商品',
      hintText: '请输入商品条码',
    );

    if (barcode != null && context.mounted) {
      final provider = context.read<WmsProvider>();
      final scannedProduct = provider.findProductByBarcode(barcode);

      if (scannedProduct != null) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => InventoryDetailScreen(product: scannedProduct),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('未找到该商品')),
        );
      }
    }
  }
}
