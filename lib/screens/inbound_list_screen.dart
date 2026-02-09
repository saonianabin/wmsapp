import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/inbound_order.dart';
import '../providers/wms_provider.dart';
import '../widgets/scan_dialog.dart';
import '../widgets/status_badge.dart';
import 'inbound_detail_screen.dart';

class InboundListScreen extends StatefulWidget {
  const InboundListScreen({super.key});

  @override
  State<InboundListScreen> createState() => _InboundListScreenState();
}

class _InboundListScreenState extends State<InboundListScreen> {
  final _searchController = TextEditingController();
  InboundStatus? _selectedStatus;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<WmsProvider>(
      builder: (context, provider, child) {
        final orders = provider.searchInboundOrders(
          _searchController.text,
          _selectedStatus,
        );

        return Column(
          children: [
            _buildSearchBar(),
            _buildStatusFilter(),
            Expanded(
              child: orders.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: orders.length,
                      itemBuilder: (context, index) {
                        return _InboundOrderCard(
                          order: orders[index],
                          onTap: () => _navigateToDetail(orders[index]),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: '搜索单号/供应商',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                      )
                    : null,
                border: const OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton.tonalIcon(
            onPressed: _onScan,
            icon: const Icon(Icons.qr_code_scanner),
            label: const Text('扫码'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusFilter() {
    final statuses = [
      null,
      InboundStatus.pending,
      InboundStatus.receiving,
      InboundStatus.received,
      InboundStatus.approved,
      InboundStatus.rejected,
    ];

    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: statuses.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final status = statuses[index];
          final isSelected = _selectedStatus == status;

          return ChoiceChip(
            selected: isSelected,
            label: Text(status?.displayName ?? '全部'),
            onSelected: (_) {
              setState(() {
                _selectedStatus = status;
              });
            },
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inbox_outlined,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            '暂无入库单',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.grey,
                ),
          ),
        ],
      ),
    );
  }

  Future<void> _onScan() async {
    final barcode = await ScanDialog.show(
      context,
      title: '扫描入库单',
      hintText: '请输入入库单号或条码',
    );

    if (barcode != null && mounted) {
      _searchController.text = barcode;
      setState(() {});
    }
  }

  void _navigateToDetail(InboundOrder order) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => InboundDetailScreen(order: order),
      ),
    );
  }
}

class _InboundOrderCard extends StatelessWidget {
  const _InboundOrderCard({
    required this.order,
    required this.onTap,
  });

  final InboundOrder order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      order.orderNo,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                  StatusBadge.inbound(status: order.status),
                ],
              ),
              const SizedBox(height: 12),
              _buildInfoRow(Icons.business, '供应商', order.supplier),
              const SizedBox(height: 8),
              _buildInfoRow(Icons.person_outline, '操作员', order.operatorName),
              const SizedBox(height: 8),
              _buildInfoRow(
                Icons.calendar_today,
                '创建时间',
                '${order.createdAt.month}/${order.createdAt.day} ${order.createdAt.hour}:${order.createdAt.minute.toString().padLeft(2, '0')}',
              ),
              const Divider(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${order.items.length} 种商品',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  Text(
                    '应收 ${order.totalExpected} / 实收 ${order.totalReceived}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: const TextStyle(color: Colors.grey),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w500),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
