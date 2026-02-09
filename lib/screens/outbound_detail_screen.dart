import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/outbound_order.dart';
import '../providers/wms_provider.dart';
import '../widgets/quantity_editor.dart';
import '../widgets/scan_dialog.dart';
import '../widgets/status_badge.dart';

class OutboundDetailScreen extends StatefulWidget {
  const OutboundDetailScreen({
    super.key,
    required this.order,
  });

  final OutboundOrder order;

  @override
  State<OutboundDetailScreen> createState() => _OutboundDetailScreenState();
}

class _OutboundDetailScreenState extends State<OutboundDetailScreen> {
  late OutboundOrder _order;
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
        title: const Text('出库单详情'),
        actions: [
          if (_order.status == OutboundStatus.shipped)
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
          _order = provider.outboundOrders.firstWhere(
            (o) => o.id == _order.id,
            orElse: () => _order,
          );

          return Column(
            children: [
              _buildHeader(provider),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _order.items.length,
                  itemBuilder: (context, index) {
                    return _buildItemCard(context, provider, index);
                  },
                ),
              ),
              if (_order.status == OutboundStatus.pending ||
                  _order.status == OutboundStatus.picking)
                _buildPickActionButtons(context, provider),
              if (_order.status == OutboundStatus.picked)
                _buildShipActionButtons(context, provider),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader(WmsProvider provider) {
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
                      '客户: ${_order.customer}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              StatusBadge.outbound(status: _order.status),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildStatCard('申请数量', _order.totalRequested.toString()),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard('拣货数量', _order.totalPicked.toString()),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard('实发数量', _order.totalShipped.toString()),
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
    final isPickEditable = _order.status == OutboundStatus.pending ||
        _order.status == OutboundStatus.picking;
    final isShipEditable = _order.status == OutboundStatus.picked;

    // 获取可用库存
    final availableQty = provider.getAvailableQuantity(item.productId);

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
                    color: Theme.of(context).colorScheme.errorContainer.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.inventory_2_outlined,
                    color: Theme.of(context).colorScheme.error,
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
                  child: _buildItemInfo('申请', '${item.requestedQty} ${item.unit}'),
                ),
                Expanded(
                  child: _buildItemInfo('货位', item.location),
                ),
                Expanded(
                  child: _buildItemInfo('可用', '$availableQty ${item.unit}'),
                ),
              ],
            ),
            if (isPickEditable) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('拣货数量:'),
                  const SizedBox(width: 12),
                  QuantityEditor(
                    value: item.pickedQty,
                    max: item.requestedQty.clamp(0, availableQty + item.pickedQty),
                    onChanged: (value) {
                      provider.updateOutboundPickedQty(_order.id, index, value);
                    },
                  ),
                ],
              ),
            ] else if (item.pickedQty > 0) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('拣货数量:'),
                  const SizedBox(width: 12),
                  Text(
                    '${item.pickedQty} ${item.unit}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ],
            if (isShipEditable) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('实发数量:'),
                  const SizedBox(width: 12),
                  QuantityEditor(
                    value: item.shippedQty,
                    max: item.pickedQty,
                    onChanged: (value) {
                      provider.updateOutboundShippedQty(_order.id, index, value);
                    },
                  ),
                ],
              ),
            ] else if (item.shippedQty > 0) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('实发数量:'),
                  const SizedBox(width: 12),
                  Text(
                    '${item.shippedQty} ${item.unit}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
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

  Widget _buildPickActionButtons(BuildContext context, WmsProvider provider) {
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
                onPressed: () => _onScanPick(provider),
                icon: const Icon(Icons.qr_code_scanner),
                label: const Text('扫码拣货'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: () => _onFinishPick(provider),
                icon: const Icon(Icons.check),
                label: const Text('完成拣货'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShipActionButtons(BuildContext context, WmsProvider provider) {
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
        child: FilledButton.icon(
          onPressed: () => _onConfirmShip(provider),
          icon: const Icon(Icons.local_shipping),
          label: const Text('确认发货'),
        ),
      ),
    );
  }

  Future<void> _onScanPick(WmsProvider provider) async {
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
    final availableQty = provider.getAvailableQuantity(item.productId);

    if (item.pickedQty >= item.requestedQty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('该商品已拣满')),
        );
      }
      return;
    }

    if (item.pickedQty >= availableQty + item.pickedQty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('库存不足')),
        );
      }
      return;
    }

    provider.updateOutboundPickedQty(
      _order.id,
      itemIndex,
      item.pickedQty + 1,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('已扫描: ${item.productName}')),
      );
    }
  }

  void _onFinishPick(WmsProvider provider) {
    // 检查是否有拣货
    if (_order.totalPicked == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请至少拣货一件商品')),
      );
      return;
    }

    provider.updateOutboundStatus(_order.id, OutboundStatus.picked);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('拣货完成，待发货')),
    );
  }

  void _onConfirmShip(WmsProvider provider) {
    // 检查是否有发货
    if (_order.totalShipped == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请确认实发数量')),
      );
      return;
    }

    provider.updateOutboundStatus(_order.id, OutboundStatus.shipped);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('已发货，待审核')),
    );
  }

  void _showApproveConfirm() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认审核通过'),
        content: const Text('审核通过后，库存将自动扣减。是否继续？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop();
              final provider = context.read<WmsProvider>();
              provider.approveOutboundOrder(_order.id, '当前用户');
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('出库单已审核通过')),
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
                hintText: '例如：数量不符、客户取消等',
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
              provider.rejectOutboundOrder(
                _order.id,
                _rejectController.text,
                '当前用户',
              );
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('出库单已驳回，库存已释放')),
              );
            },
            child: const Text('确认拒绝'),
          ),
        ],
      ),
    );
  }
}
