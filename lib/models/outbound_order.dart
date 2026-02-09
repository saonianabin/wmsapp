import 'package:flutter/material.dart';

enum OutboundStatus {
  pending,
  picking,
  picked,
  shipped,
  approved,
  rejected,
}

class OutboundItem {
  OutboundItem({
    required this.productId,
    required this.productName,
    required this.barcode,
    required this.spec,
    required this.unit,
    required this.requestedQty,
    required this.location,
    this.pickedQty = 0,
    this.shippedQty = 0,
  });

  final String productId;
  final String productName;
  final String barcode;
  final String spec;
  final String unit;
  final int requestedQty;
  String location;
  int pickedQty;
  int shippedQty;

  OutboundItem copyWith({
    String? productId,
    String? productName,
    String? barcode,
    String? spec,
    String? unit,
    int? requestedQty,
    String? location,
    int? pickedQty,
    int? shippedQty,
  }) {
    return OutboundItem(
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      barcode: barcode ?? this.barcode,
      spec: spec ?? this.spec,
      unit: unit ?? this.unit,
      requestedQty: requestedQty ?? this.requestedQty,
      location: location ?? this.location,
      pickedQty: pickedQty ?? this.pickedQty,
      shippedQty: shippedQty ?? this.shippedQty,
    );
  }
}

class OutboundOrder {
  OutboundOrder({
    required this.id,
    required this.orderNo,
    required this.customer,
    required this.warehouseId,
    required this.status,
    required this.items,
    required this.operatorName,
    required this.createdAt,
    this.shippedAt,
    this.rejectedAt,
    this.rejectReason,
    this.note,
  });

  final String id;
  final String orderNo;
  final String customer;
  final String warehouseId;
  OutboundStatus status;
  List<OutboundItem> items;
  final String operatorName;
  final DateTime createdAt;
  DateTime? shippedAt;
  DateTime? rejectedAt;
  String? rejectReason;
  String? note;

  int get totalRequested => items.fold(0, (sum, item) => sum + item.requestedQty);
  int get totalPicked => items.fold(0, (sum, item) => sum + item.pickedQty);
  int get totalShipped => items.fold(0, (sum, item) => sum + item.shippedQty);
  bool get isCompleted => status == OutboundStatus.approved;

  OutboundOrder copyWith({
    String? id,
    String? orderNo,
    String? customer,
    String? warehouseId,
    OutboundStatus? status,
    List<OutboundItem>? items,
    String? operatorName,
    DateTime? createdAt,
    DateTime? shippedAt,
    DateTime? rejectedAt,
    String? rejectReason,
    String? note,
  }) {
    return OutboundOrder(
      id: id ?? this.id,
      orderNo: orderNo ?? this.orderNo,
      customer: customer ?? this.customer,
      warehouseId: warehouseId ?? this.warehouseId,
      status: status ?? this.status,
      items: items ?? this.items,
      operatorName: operatorName ?? this.operatorName,
      createdAt: createdAt ?? this.createdAt,
      shippedAt: shippedAt ?? this.shippedAt,
      rejectedAt: rejectedAt ?? this.rejectedAt,
      rejectReason: rejectReason ?? this.rejectReason,
      note: note ?? this.note,
    );
  }
}

extension OutboundStatusExtension on OutboundStatus {
  String get displayName {
    switch (this) {
      case OutboundStatus.pending:
        return '待拣货';
      case OutboundStatus.picking:
        return '拣货中';
      case OutboundStatus.picked:
        return '待发货';
      case OutboundStatus.shipped:
        return '已发货';
      case OutboundStatus.approved:
        return '已完成';
      case OutboundStatus.rejected:
        return '已驳回';
    }
  }

  Color get color {
    switch (this) {
      case OutboundStatus.pending:
        return const Color(0xFF9E9E9E);
      case OutboundStatus.picking:
        return const Color(0xFF2196F3);
      case OutboundStatus.picked:
        return const Color(0xFFFF9800);
      case OutboundStatus.shipped:
        return const Color(0xFF9C27B0);
      case OutboundStatus.approved:
        return const Color(0xFF4CAF50);
      case OutboundStatus.rejected:
        return const Color(0xFFF44336);
    }
  }
}
