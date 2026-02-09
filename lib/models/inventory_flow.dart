import 'package:flutter/material.dart';

enum FlowType { inbound, outbound, adjust, freeze, unfreeze }

class InventoryFlow {
  InventoryFlow({
    required this.id,
    required this.productId,
    required this.productName,
    required this.location,
    required this.flowType,
    required this.quantity,
    required this.beforeQty,
    required this.afterQty,
    required this.operatorName,
    required this.createdAt,
    this.orderNo,
    this.note,
  });

  final String id;
  final String productId;
  final String productName;
  final String location;
  final FlowType flowType;
  final int quantity;
  final int beforeQty;
  final int afterQty;
  final String operatorName;
  final DateTime createdAt;
  final String? orderNo;
  final String? note;

  InventoryFlow copyWith({
    String? id,
    String? productId,
    String? productName,
    String? location,
    FlowType? flowType,
    int? quantity,
    int? beforeQty,
    int? afterQty,
    String? operatorName,
    DateTime? createdAt,
    String? orderNo,
    String? note,
  }) {
    return InventoryFlow(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      location: location ?? this.location,
      flowType: flowType ?? this.flowType,
      quantity: quantity ?? this.quantity,
      beforeQty: beforeQty ?? this.beforeQty,
      afterQty: afterQty ?? this.afterQty,
      operatorName: operatorName ?? this.operatorName,
      createdAt: createdAt ?? this.createdAt,
      orderNo: orderNo ?? this.orderNo,
      note: note ?? this.note,
    );
  }
}

extension FlowTypeExtension on FlowType {
  String get displayName {
    switch (this) {
      case FlowType.inbound:
        return '入库';
      case FlowType.outbound:
        return '出库';
      case FlowType.adjust:
        return '调整';
      case FlowType.freeze:
        return '冻结';
      case FlowType.unfreeze:
        return '解冻';
    }
  }

  IconData get icon {
    switch (this) {
      case FlowType.inbound:
        return Icons.call_received;
      case FlowType.outbound:
        return Icons.call_made;
      case FlowType.adjust:
        return Icons.tune;
      case FlowType.freeze:
        return Icons.lock_outline;
      case FlowType.unfreeze:
        return Icons.lock_open_outlined;
    }
  }

  Color get color {
    switch (this) {
      case FlowType.inbound:
        return const Color(0xFF4CAF50);
      case FlowType.outbound:
        return const Color(0xFFF44336);
      case FlowType.adjust:
        return const Color(0xFF2196F3);
      case FlowType.freeze:
        return const Color(0xFFFF9800);
      case FlowType.unfreeze:
        return const Color(0xFF9C27B0);
    }
  }
}
