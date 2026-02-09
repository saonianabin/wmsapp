import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/inbound_order.dart';
import '../providers/wms_provider.dart';
import '../widgets/quantity_editor.dart';
import '../widgets/scan_dialog.dart';
import '../widgets/status_badge.dart';

class InboundDetailScreen extends StatefulWidget {
  const InboundDetailScreen({
    super.key,
    required this.order,
  });

  final InboundOrder order;

  @override
  State<InboundDetailScreen> createState() => _InboundDetailScreenState();
}

class _InboundDetailScreenState extends State<InboundDetailScreen> {
  late InboundOrder _order;
  final _rejectController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _order = widget.order;
  }

  @override
  void dispose() {
    _rejectController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('入库单详情'),
        actions: [
          if (_order.status == InboundStatus.received)
            PopupMenuButton<String>(
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'approve',
                  child: Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.green),
                      SizedBox(width: 8),
                      Text('审核通过'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'reject',
                  child: Row(
                    children: [
                      Icon(Icons.cancel, color: Colors.red),
                      SizedBox(width: 8),
                      Text('审核拒绝'),
                    ],
                  ),
                ),
              ],
              onSelected: (value) {
                if (value == 'approve') {
                  _showApproveConfirm();
                } else if (value == 'reject') {
                  _showRejectDialog();
                }
              },
            ),
        ],
      ),
      body: Consumer<WmsProvider>(
        builder: (context, provider, child) {
          // 更新订单状态
          _order = provider.inboundOrders.firstWhere(
            (o) => o.id == _order.id,
            orElse: () => _order,
          );

          return Column(
            children: [
              _buildHeader(),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _order.items.length,
                  itemBuilder: (context, index) {
                    return _buildItemCard(context, provider, index);
                  },
                ),
              ),
              if (_order.status == InboundStatus.pending ||
                  _order.status == InboundStatus.receiving)
                _buildActionButtons(context, provider),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _order.orderNo,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '供应商: ${_order.supplier}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              StatusBadge.inbound(status: _order.status),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildStatCard('应收数量', _order.totalExpected.toString()),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard('实收数量', _order.totalReceived.toString()),
              ),
            ],
          ),
          if (_order.rejectReason != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: Colors.red, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '驳回原因: ${_order.rejectReason}',
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildItemCard(BuildContext context, WmsProvider provider, int index) {
    final item = _order.items[index];
    final isEditable = _order.status == InboundStatus.pending ||
        _order.status == InboundStatus.receiving;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.inventory_2_outlined,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.productName,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${item.spec} · ${item.barcode}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              children: [
                Expanded(
                  child: _buildItemInfo('应收', '${item.expectedQty} ${item.unit}'),
                ),
                Expanded(
                  child: _buildItemInfo('货位', item.location),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Text('实收数量:'),
                const SizedBox(width: 12),
                if (isEditable)
                  QuantityEditor(
                    value: item.receivedQty,
                    max: item.expectedQty * 2,
                    onChanged: (value) {
                      provider.updateInboundReceivedQty(_order.id, index, value);
                    },
                  )
                else
                  Text(
                    '${item.receivedQty} ${item.unit}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
              ],
            ),
            if (isEditable) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('存放货位:'),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _onScanLocation(provider, index),
                      icon: const Icon(Icons.qr_code_scanner, size: 18),
                      label: Text(item.location),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildItemInfo(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context, WmsProvider provider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _onScanReceive(provider),
                icon: const Icon(Icons.qr_code_scanner),
                label: const Text('扫码收货'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: () => _onFinishReceive(provider),
                icon: const Icon(Icons.check),
                label: const Text('完成收货'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _onScanLocation(WmsProvider provider, int itemIndex) async {
    final barcode = await ScanDialog.show(
      context,
      title: '扫描货位',
      hintText: '请输入货位编码',
    );

    if (barcode != null && mounted) {
      provider.updateInboundLocation(_order.id, itemIndex, barcode);
    }
  }

  Future<void> _onScanReceive(WmsProvider provider) async {
    final barcode = await ScanDialog.show(
      context,
      title: '扫描商品',
      hintText: '请输入商品条码',
    );

    if (barcode == null || !mounted) return;

    // 查找对应的商品
    final itemIndex = _order.items.indexWhere((item) => item.barcode == barcode);
    if (itemIndex == -1) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('未找到该商品')),
        );
      }
      return;
    }

    final item = _order.items[itemIndex];
    if (item.receivedQty >= item.expectedQty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('该商品已收满')),
        );
      }
      return;
    }

    provider.updateInboundReceivedQty(
      _order.id,
      itemIndex,
      item.receivedQty + 1,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('已扫描: ${item.productName}')),
      );
    }
  }

  void _onFinishReceive(WmsProvider provider) {
    // 检查是否有收货
    if (_order.totalReceived == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请至少收货一件商品')),
      );
      return;
    }

    provider.updateInboundStatus(_order.id, InboundStatus.received);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('收货完成，待审核')),
    );
  }

  void _showApproveConfirm() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认审核通过'),
        content: const Text('审核通过后，库存将自动增加。是否继续？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop();
              final provider = context.read<WmsProvider>();
              provider.approveInboundOrder(_order.id, '当前用户');
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('入库单已审核通过')),
              );
            },
            child: const Text('确认'),
          ),
        ],
      ),
    );
  }

  void _showRejectDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('审核拒绝'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('请输入拒绝原因：'),
            const SizedBox(height: 12),
            TextField(
              controller: _rejectController,
              decoration: const InputDecoration(
                hintText: '例如：数量不符、品质问题等',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () {
              if (_rejectController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('请输入拒绝原因')),
                );
                return;
              }
              Navigator.of(context).pop();
              final provider = context.read<WmsProvider>();
              provider.rejectInboundOrder(
                _order.id,
                _rejectController.text,
                '当前用户',
              );
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('入库单已驳回')),
              );
            },
            child: const Text('确认拒绝'),
          ),
        ],
      ),
    );
  }
}
