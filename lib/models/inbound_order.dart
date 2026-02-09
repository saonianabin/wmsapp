import 'package:flutter/material.dart';

enum InboundStatus {
  pending,
  receiving,
  received,
  approved,
  rejected,
}

class InboundItem {
  InboundItem({
    required this.productId,
    required this.productName,
    required this.barcode,
    required this.spec,
    required this.unit,
    required this.expectedQty,
    required this.location,
    this.receivedQty = 0,
  });

  final String productId;
  final String productName;
  final String barcode;
  final String spec;
  final String unit;
  final int expectedQty;
  String location;
  int receivedQty;

  InboundItem copyWith({
    String? productId,
    String? productName,
    String? barcode,
    String? spec,
    String? unit,
    int? expectedQty,
    String? location,
    int? receivedQty,
  }) {
    return InboundItem(
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      barcode: barcode ?? this.barcode,
      spec: spec ?? this.spec,
      unit: unit ?? this.unit,
      expectedQty: expectedQty ?? this.expectedQty,
      location: location ?? this.location,
      receivedQty: receivedQty ?? this.receivedQty,
    );
  }
}

class InboundOrder {
  InboundOrder({
    required this.id,
    required this.orderNo,
    required this.supplier,
    required this.warehouseId,
    required this.status,
    required this.items,
    required this.operatorName,
    required this.createdAt,
    this.approvedAt,
    this.rejectedAt,
    this.rejectReason,
    this.note,
  });

  final String id;
  final String orderNo;
  final String supplier;
  final String warehouseId;
  InboundStatus status;
  List<InboundItem> items;
  final String operatorName;
  final DateTime createdAt;
  DateTime? approvedAt;
  DateTime? rejectedAt;
  String? rejectReason;
  String? note;

  int get totalExpected => items.fold(0, (sum, item) => sum + item.expectedQty);
  int get totalReceived => items.fold(0, (sum, item) => sum + item.receivedQty);
  bool get isCompleted => status == InboundStatus.approved;

  InboundOrder copyWith({
    String? id,
    String? orderNo,
    String? supplier,
    String? warehouseId,
    InboundStatus? status,
    List<InboundItem>? items,
    String? operatorName,
    DateTime? createdAt,
    DateTime? approvedAt,
    DateTime? rejectedAt,
    String? rejectReason,
    String? note,
  }) {
    return InboundOrder(
      id: id ?? this.id,
      orderNo: orderNo ?? this.orderNo,
      supplier: supplier ?? this.supplier,
      warehouseId: warehouseId ?? this.warehouseId,
      status: status ?? this.status,
      items: items ?? this.items,
      operatorName: operatorName ?? this.operatorName,
      createdAt: createdAt ?? this.createdAt,
      approvedAt: approvedAt ?? this.approvedAt,
      rejectedAt: rejectedAt ?? this.rejectedAt,
      rejectReason: rejectReason ?? this.rejectReason,
      note: note ?? this.note,
    );
  }
}

extension InboundStatusExtension on InboundStatus {
  String get displayName {
    switch (this) {
      case InboundStatus.pending:
        return '待收货';
      case InboundStatus.receiving:
        return '收货中';
      case InboundStatus.received:
        return '待审核';
      case InboundStatus.approved:
        return '已入库';
      case InboundStatus.rejected:
        return '已驳回';
    }
  }

  Color get color {
    switch (this) {
      case InboundStatus.pending:
        return const Color(0xFF9E9E9E);
      case InboundStatus.receiving:
        return const Color(0xFF2196F3);
      case InboundStatus.received:
        return const Color(0xFFFF9800);
      case InboundStatus.approved:
        return const Color(0xFF4CAF50);
      case InboundStatus.rejected:
        return const Color(0xFFF44336);
    }
  }
}
