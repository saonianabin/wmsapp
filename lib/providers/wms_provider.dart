import 'package:flutter/material.dart';
import '../models/inbound_order.dart';
import '../models/outbound_order.dart';
import '../models/inventory_record.dart';
import '../models/inventory_flow.dart';
import '../models/product.dart';

class WmsProvider extends ChangeNotifier {
  // ========== 数据存储 ==========
  final List<Product> _products = [];
  final List<InventoryRecord> _inventoryRecords = [];
  final List<InboundOrder> _inboundOrders = [];
  final List<OutboundOrder> _outboundOrders = [];
  final List<InventoryFlow> _inventoryFlows = [];

  // ========== 获取数据 ==========
  List<Product> get products => List.unmodifiable(_products);
  List<InventoryRecord> get inventoryRecords => List.unmodifiable(_inventoryRecords);
  List<InboundOrder> get inboundOrders => List.unmodifiable(_inboundOrders);
  List<OutboundOrder> get outboundOrders => List.unmodifiable(_outboundOrders);
  List<InventoryFlow> get inventoryFlows => List.unmodifiable(_inventoryFlows);

  // 获取可用库存
  int getAvailableQuantity(String productId) {
    return _inventoryRecords
        .where((r) => r.productId == productId)
        .fold(0, (sum, r) => sum + r.availableQuantity);
  }

  // 获取现有库存
  int getCurrentQuantity(String productId) {
    return _inventoryRecords
        .where((r) => r.productId == productId)
        .fold(0, (sum, r) => sum + r.quantity);
  }

  // 获取冻结库存
  int getFrozenQuantity(String productId) {
    return _inventoryRecords
        .where((r) => r.productId == productId)
        .fold(0, (sum, r) => sum + r.frozenQuantity);
  }

  // 获取产品库存记录
  List<InventoryRecord> getProductInventory(String productId) {
    return _inventoryRecords.where((r) => r.productId == productId).toList();
  }

  // 根据条码查找产品
  Product? findProductByBarcode(String barcode) {
    try {
      return _products.firstWhere((p) => p.barcode == barcode);
    } catch (e) {
      return null;
    }
  }

  // 搜索产品
  List<Product> searchProducts(String query) {
    if (query.isEmpty) return _products;
    final lowerQuery = query.toLowerCase();
    return _products.where((p) {
      return p.name.toLowerCase().contains(lowerQuery) ||
          p.sku.toLowerCase().contains(lowerQuery) ||
          p.barcode.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  // 搜索入库单
  List<InboundOrder> searchInboundOrders(String query, InboundStatus? status) {
    var result = _inboundOrders;
    if (status != null) {
      result = result.where((o) => o.status == status).toList();
    }
    if (query.isNotEmpty) {
      final lowerQuery = query.toLowerCase();
      result = result.where((o) {
        return o.orderNo.toLowerCase().contains(lowerQuery) ||
            o.supplier.toLowerCase().contains(lowerQuery);
      }).toList();
    }
    return result;
  }

  // 搜索出库单
  List<OutboundOrder> searchOutboundOrders(String query, OutboundStatus? status) {
    var result = _outboundOrders;
    if (status != null) {
      result = result.where((o) => o.status == status).toList();
    }
    if (query.isNotEmpty) {
      final lowerQuery = query.toLowerCase();
      result = result.where((o) {
        return o.orderNo.toLowerCase().contains(lowerQuery) ||
            o.customer.toLowerCase().contains(lowerQuery);
      }).toList();
    }
    return result;
  }

  // ========== 入库操作 ==========
  // 创建入库单
  void createInboundOrder(InboundOrder order) {
    _inboundOrders.add(order);
    notifyListeners();
  }

  // 更新入库单收货数量
  void updateInboundReceivedQty(String orderId, int itemIndex, int qty) {
    final order = _inboundOrders.firstWhere((o) => o.id == orderId);
    if (itemIndex >= 0 && itemIndex < order.items.length) {
      order.items[itemIndex].receivedQty = qty;
      notifyListeners();
    }
  }

  // 更新入库单货位
  void updateInboundLocation(String orderId, int itemIndex, String location) {
    final order = _inboundOrders.firstWhere((o) => o.id == orderId);
    if (itemIndex >= 0 && itemIndex < order.items.length) {
      order.items[itemIndex].location = location;
      notifyListeners();
    }
  }

  // 更新入库单状态
  void updateInboundStatus(String orderId, InboundStatus status) {
    final order = _inboundOrders.firstWhere((o) => o.id == orderId);
    order.status = status;
    notifyListeners();
  }

  // 审核通过入库单 - 增加库存
  void approveInboundOrder(String orderId, String operatorName) {
    final order = _inboundOrders.firstWhere((o) => o.id == orderId);
    if (order.status != InboundStatus.received) return;

    for (final item in order.items) {
      if (item.receivedQty <= 0) continue;

      // 查找或创建库存记录
      var record = _inventoryRecords.firstWhere(
        (r) => r.productId == item.productId && r.location == item.location,
        orElse: () {
          final newRecord = InventoryRecord(
            id: 'INV-${DateTime.now().millisecondsSinceEpoch}-${_inventoryRecords.length}',
            productId: item.productId,
            warehouseId: order.warehouseId,
            location: item.location,
            quantity: 0,
            frozenQuantity: 0,
            lastUpdated: DateTime.now(),
          );
          _inventoryRecords.add(newRecord);
          return newRecord;
        },
      );

      // 记录流水
      final beforeQty = record.quantity;
      record.quantity += item.receivedQty;
      record.lastUpdated = DateTime.now();

      _inventoryFlows.add(InventoryFlow(
        id: 'FL-${DateTime.now().millisecondsSinceEpoch}-${_inventoryFlows.length}',
        productId: item.productId,
        productName: item.productName,
        location: item.location,
        flowType: FlowType.inbound,
        quantity: item.receivedQty,
        beforeQty: beforeQty,
        afterQty: record.quantity,
        operatorName: operatorName,
        createdAt: DateTime.now(),
        orderNo: order.orderNo,
        note: '入库审核通过',
      ));
    }

    order.status = InboundStatus.approved;
    order.approvedAt = DateTime.now();
    notifyListeners();
  }

  // 审核拒绝入库单
  void rejectInboundOrder(String orderId, String reason, String operatorName) {
    final order = _inboundOrders.firstWhere((o) => o.id == orderId);
    order.status = InboundStatus.rejected;
    order.rejectReason = reason;
    order.rejectedAt = DateTime.now();
    notifyListeners();
  }

  // ========== 出库操作 ==========
  // 创建出库单并冻结库存
  void createOutboundOrder(OutboundOrder order) {
    _outboundOrders.add(order);

    // 冻结库存
    for (final item in order.items) {
      var records = _inventoryRecords
          .where((r) => r.productId == item.productId && r.location == item.location)
          .toList();

      int remainingToFreeze = item.requestedQty;
      for (var record in records) {
        if (remainingToFreeze <= 0) break;
        final canFreeze = record.availableQuantity;
        if (canFreeze > 0) {
          final freezeQty = canFreeze < remainingToFreeze ? canFreeze : remainingToFreeze;
          record.frozenQuantity += freezeQty;
          remainingToFreeze -= freezeQty;

          // 记录流水
          _inventoryFlows.add(InventoryFlow(
            id: 'FL-${DateTime.now().millisecondsSinceEpoch}-${_inventoryFlows.length}',
            productId: item.productId,
            productName: item.productName,
            location: item.location,
            flowType: FlowType.freeze,
            quantity: freezeQty,
            beforeQty: record.frozenQuantity - freezeQty,
            afterQty: record.frozenQuantity,
            operatorName: order.operatorName,
            createdAt: DateTime.now(),
            orderNo: order.orderNo,
            note: '出库单创建，冻结库存',
          ));
        }
      }
    }

    notifyListeners();
  }

  // 更新出库单拣货数量
  void updateOutboundPickedQty(String orderId, int itemIndex, int qty) {
    final order = _outboundOrders.firstWhere((o) => o.id == orderId);
    if (itemIndex >= 0 && itemIndex < order.items.length) {
      order.items[itemIndex].pickedQty = qty;
      notifyListeners();
    }
  }

  // 更新出库单发货数量
  void updateOutboundShippedQty(String orderId, int itemIndex, int qty) {
    final order = _outboundOrders.firstWhere((o) => o.id == orderId);
    if (itemIndex >= 0 && itemIndex < order.items.length) {
      order.items[itemIndex].shippedQty = qty;
      notifyListeners();
    }
  }

  // 更新出库单状态
  void updateOutboundStatus(String orderId, OutboundStatus status) {
    final order = _outboundOrders.firstWhere((o) => o.id == orderId);
    order.status = status;
    notifyListeners();
  }

  // 审核通过出库单 - 扣减库存
  void approveOutboundOrder(String orderId, String operatorName) {
    final order = _outboundOrders.firstWhere((o) => o.id == orderId);
    if (order.status != OutboundStatus.shipped) return;

    for (final item in order.items) {
      if (item.shippedQty <= 0) continue;

      var record = _inventoryRecords.firstWhere(
        (r) => r.productId == item.productId && r.location == item.location,
        orElse: () => throw Exception('库存记录不存在'),
      );

      // 记录流水
      final beforeQty = record.quantity;
      record.quantity -= item.shippedQty;
      record.frozenQuantity -= item.shippedQty;
      record.lastUpdated = DateTime.now();

      _inventoryFlows.add(InventoryFlow(
        id: 'FL-${DateTime.now().millisecondsSinceEpoch}-${_inventoryFlows.length}',
        productId: item.productId,
        productName: item.productName,
        location: item.location,
        flowType: FlowType.outbound,
        quantity: item.shippedQty,
        beforeQty: beforeQty,
        afterQty: record.quantity,
        operatorName: operatorName,
        createdAt: DateTime.now(),
        orderNo: order.orderNo,
        note: '出库审核通过',
      ));
    }

    order.status = OutboundStatus.approved;
    notifyListeners();
  }

  // 审核拒绝出库单 - 释放冻结库存
  void rejectOutboundOrder(String orderId, String reason, String operatorName) {
    final order = _outboundOrders.firstWhere((o) => o.id == orderId);

    // 释放冻结库存
    for (final item in order.items) {
      var records = _inventoryRecords
          .where((r) => r.productId == item.productId && r.location == item.location)
          .toList();

      int remainingToUnfreeze = item.requestedQty;
      for (var record in records) {
        if (remainingToUnfreeze <= 0) break;
        final canUnfreeze = record.frozenQuantity;
        if (canUnfreeze > 0) {
          final unfreezeQty = canUnfreeze < remainingToUnfreeze ? canUnfreeze : remainingToUnfreeze;
          record.frozenQuantity -= unfreezeQty;
          remainingToUnfreeze -= unfreezeQty;

          // 记录流水
          _inventoryFlows.add(InventoryFlow(
            id: 'FL-${DateTime.now().millisecondsSinceEpoch}-${_inventoryFlows.length}',
            productId: item.productId,
            productName: item.productName,
            location: item.location,
            flowType: FlowType.unfreeze,
            quantity: unfreezeQty,
            beforeQty: record.frozenQuantity + unfreezeQty,
            afterQty: record.frozenQuantity,
            operatorName: operatorName,
            createdAt: DateTime.now(),
            orderNo: order.orderNo,
            note: '出库单驳回，释放冻结库存',
          ));
        }
      }
    }

    order.status = OutboundStatus.rejected;
    order.rejectReason = reason;
    order.rejectedAt = DateTime.now();
    notifyListeners();
  }

  // ========== 初始化数据 ==========
  void initializeData() {
    // 初始化产品
    _products.addAll([
      Product(
        id: 'P001',
        sku: 'SKU-1001',
        name: '不锈钢螺丝 M6',
        category: '五金紧固件',
        barcode: '6901234567890',
        unit: '盒',
        spec: 'M6×20mm',
        supplier: '苏州精工供应链',
        location: 'A-01-01',
        imageUrl: null,
      ),
      Product(
        id: 'P002',
        sku: 'SKU-1002',
        name: '防静电周转箱 600*400',
        category: '包装容器',
        barcode: '6901234567999',
        unit: '个',
        spec: '600×400×280mm',
        supplier: '宁波物流器具',
        location: 'B-02-03',
        imageUrl: null,
      ),
      Product(
        id: 'P003',
        sku: 'SKU-1003',
        name: '工业润滑油 18L',
        category: '化工耗材',
        barcode: '6901234567001',
        unit: '桶',
        spec: '18L/桶',
        supplier: '上海润滑科技',
        location: 'C-03-02',
        imageUrl: null,
      ),
      Product(
        id: 'P004',
        sku: 'SKU-1004',
        name: '智能温湿度传感器',
        category: '设备配件',
        barcode: '6901234567222',
        unit: '套',
        spec: 'WiFi版',
        supplier: '杭州智仓设备',
        location: 'D-01-04',
        imageUrl: null,
      ),
      Product(
        id: 'P005',
        sku: 'SKU-1005',
        name: 'RFID 标签 50mm',
        category: '信息耗材',
        barcode: '6901234567333',
        unit: '包',
        spec: '50mm×50mm',
        supplier: '深圳识别科技',
        location: 'A-02-05',
        imageUrl: null,
      ),
    ]);

    // 初始化库存
    _inventoryRecords.addAll([
      InventoryRecord(
        id: 'INV001',
        productId: 'P001',
        warehouseId: 'W001',
        location: 'A-01-01',
        quantity: 320,
        frozenQuantity: 0,
        lastUpdated: DateTime.now(),
      ),
      InventoryRecord(
        id: 'INV002',
        productId: 'P002',
        warehouseId: 'W001',
        location: 'B-02-03',
        quantity: 65,
        frozenQuantity: 0,
        lastUpdated: DateTime.now(),
      ),
      InventoryRecord(
        id: 'INV003',
        productId: 'P003',
        warehouseId: 'W001',
        location: 'C-03-02',
        quantity: 24,
        frozenQuantity: 0,
        lastUpdated: DateTime.now(),
      ),
      InventoryRecord(
        id: 'INV004',
        productId: 'P004',
        warehouseId: 'W001',
        location: 'D-01-04',
        quantity: 12,
        frozenQuantity: 0,
        lastUpdated: DateTime.now(),
      ),
      InventoryRecord(
        id: 'INV005',
        productId: 'P005',
        warehouseId: 'W001',
        location: 'A-02-05',
        quantity: 40,
        frozenQuantity: 0,
        lastUpdated: DateTime.now(),
      ),
    ]);

    // 初始化入库单
    _inboundOrders.addAll([
      InboundOrder(
        id: 'IN001',
        orderNo: 'IN-20240410-001',
        supplier: '苏州精工供应链',
        warehouseId: 'W001',
        status: InboundStatus.approved,
        items: [
          InboundItem(
            productId: 'P001',
            productName: '不锈钢螺丝 M6',
            barcode: '6901234567890',
            spec: 'M6×20mm',
            unit: '盒',
            expectedQty: 120,
            location: 'A-01-01',
            receivedQty: 120,
          ),
        ],
        operatorName: '李想',
        createdAt: DateTime(2024, 4, 10, 9, 0),
        approvedAt: DateTime(2024, 4, 10, 10, 30),
        note: '供应商补货，已完成质检',
      ),
      InboundOrder(
        id: 'IN002',
        orderNo: 'IN-20240409-001',
        supplier: '上海润滑科技',
        warehouseId: 'W001',
        status: InboundStatus.approved,
        items: [
          InboundItem(
            productId: 'P003',
            productName: '工业润滑油 18L',
            barcode: '6901234567001',
            spec: '18L/桶',
            unit: '桶',
            expectedQty: 10,
            location: 'C-03-02',
            receivedQty: 10,
          ),
        ],
        operatorName: '王斌',
        createdAt: DateTime(2024, 4, 9, 9, 10),
        approvedAt: DateTime(2024, 4, 9, 11, 0),
        note: '紧急补货入库',
      ),
      InboundOrder(
        id: 'IN003',
        orderNo: 'IN-20240411-001',
        supplier: '深圳识别科技',
        warehouseId: 'W001',
        status: InboundStatus.received,
        items: [
          InboundItem(
            productId: 'P005',
            productName: 'RFID 标签 50mm',
            barcode: '6901234567333',
            spec: '50mm×50mm',
            unit: '包',
            expectedQty: 100,
            location: 'A-02-05',
            receivedQty: 98,
          ),
        ],
        operatorName: '陈杰',
        createdAt: DateTime(2024, 4, 11, 14, 0),
        note: '新到货品，待审核',
      ),
    ]);

    // 初始化出库单
    _outboundOrders.addAll([
      OutboundOrder(
        id: 'OUT001',
        orderNo: 'OUT-20240409-001',
        customer: '苏州装配线',
        warehouseId: 'W001',
        status: OutboundStatus.approved,
        items: [
          OutboundItem(
            productId: 'P002',
            productName: '防静电周转箱 600*400',
            barcode: '6901234567999',
            spec: '600×400×280mm',
            unit: '个',
            requestedQty: 20,
            location: 'B-02-03',
            pickedQty: 20,
            shippedQty: 20,
          ),
        ],
        operatorName: '周敏',
        createdAt: DateTime(2024, 4, 9, 14, 0),
        shippedAt: DateTime(2024, 4, 9, 16, 30),
        note: '发往苏州装配线',
      ),
      OutboundOrder(
        id: 'OUT002',
        orderNo: 'OUT-20240408-001',
        customer: '华北仓调拨',
        warehouseId: 'W001',
        status: OutboundStatus.approved,
        items: [
          OutboundItem(
            productId: 'P004',
            productName: '智能温湿度传感器',
            barcode: '6901234567222',
            spec: 'WiFi版',
            unit: '套',
            requestedQty: 4,
            location: 'D-01-04',
            pickedQty: 4,
            shippedQty: 4,
          ),
        ],
        operatorName: '林晓',
        createdAt: DateTime(2024, 4, 8, 13, 0),
        shippedAt: DateTime(2024, 4, 8, 15, 20),
        note: '出库至华北仓调拨',
      ),
      OutboundOrder(
        id: 'OUT003',
        orderNo: 'OUT-20240411-002',
        customer: '生产线领用',
        warehouseId: 'W001',
        status: OutboundStatus.shipped,
        items: [
          OutboundItem(
            productId: 'P001',
            productName: '不锈钢螺丝 M6',
            barcode: '6901234567890',
            spec: 'M6×20mm',
            unit: '盒',
            requestedQty: 50,
            location: 'A-01-01',
            pickedQty: 50,
            shippedQty: 50,
          ),
        ],
        operatorName: '陈杰',
        createdAt: DateTime(2024, 4, 11, 9, 0),
        shippedAt: DateTime(2024, 4, 11, 11, 0),
        note: '生产线领用',
      ),
    ]);

    // 初始化流水
    _inventoryFlows.addAll([
      InventoryFlow(
        id: 'FL001',
        productId: 'P001',
        productName: '不锈钢螺丝 M6',
        location: 'A-01-01',
        flowType: FlowType.inbound,
        quantity: 120,
        beforeQty: 200,
        afterQty: 320,
        operatorName: '李想',
        createdAt: DateTime(2024, 4, 10, 10, 30),
        orderNo: 'IN-20240410-001',
        note: '入库审核通过',
      ),
      InventoryFlow(
        id: 'FL002',
        productId: 'P003',
        productName: '工业润滑油 18L',
        location: 'C-03-02',
        flowType: FlowType.inbound,
        quantity: 10,
        beforeQty: 14,
        afterQty: 24,
        operatorName: '王斌',
        createdAt: DateTime(2024, 4, 9, 11, 0),
        orderNo: 'IN-20240409-001',
        note: '入库审核通过',
      ),
      InventoryFlow(
        id: 'FL003',
        productId: 'P002',
        productName: '防静电周转箱 600*400',
        location: 'B-02-03',
        flowType: FlowType.outbound,
        quantity: 20,
        beforeQty: 85,
        afterQty: 65,
        operatorName: '周敏',
        createdAt: DateTime(2024, 4, 9, 16, 30),
        orderNo: 'OUT-20240409-001',
        note: '出库审核通过',
      ),
      InventoryFlow(
        id: 'FL004',
        productId: 'P004',
        productName: '智能温湿度传感器',
        location: 'D-01-04',
        flowType: FlowType.outbound,
        quantity: 4,
        beforeQty: 16,
        afterQty: 12,
        operatorName: '林晓',
        createdAt: DateTime(2024, 4, 8, 15, 20),
        orderNo: 'OUT-20240408-001',
        note: '出库审核通过',
      ),
    ]);

    notifyListeners();
  }

  // ========== 看板统计 ==========
  Map<String, dynamic> getDashboardStats() {
    final today = DateTime.now();
    final todayStart = DateTime(today.year, today.month, today.day);

    final totalSku = _products.length;
    final lowStockCount = _products.where((p) {
      final available = getAvailableQuantity(p.id);
      return available < 20; // 假设安全库存为20
    }).length;

    final todayInbound = _inboundOrders.where((o) {
      return o.status == InboundStatus.approved &&
          o.approvedAt != null &&
          o.approvedAt!.isAfter(todayStart);
    }).length;

    final todayOutbound = _outboundOrders.where((o) {
      return o.status == OutboundStatus.approved &&
          o.shippedAt != null &&
          o.shippedAt!.isAfter(todayStart);
    }).length;

    final pendingInbound = _inboundOrders
        .where((o) => o.status == InboundStatus.pending || o.status == InboundStatus.receiving)
        .length;

    final pendingOutbound = _outboundOrders
        .where((o) => o.status == OutboundStatus.pending || o.status == OutboundStatus.picking)
        .length;

    return {
      'totalSku': totalSku,
      'lowStockCount': lowStockCount,
      'todayInbound': todayInbound,
      'todayOutbound': todayOutbound,
      'pendingInbound': pendingInbound,
      'pendingOutbound': pendingOutbound,
      'recentFlows': _inventoryFlows.take(5).toList(),
    };
  }
}
