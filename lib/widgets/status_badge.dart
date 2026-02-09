import 'package:flutter/material.dart';
import '../models/inbound_order.dart';
import '../models/outbound_order.dart';
import '../models/inventory_flow.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge.inbound({
    super.key,
    required InboundStatus status,
  })  : _inboundStatus = status,
        _outboundStatus = null,
        _flowType = null;

  const StatusBadge.outbound({
    super.key,
    required OutboundStatus status,
  })  : _inboundStatus = null,
        _outboundStatus = status,
        _flowType = null;

  const StatusBadge.flow({
    super.key,
    required FlowType type,
  })  : _inboundStatus = null,
        _outboundStatus = null,
        _flowType = type;

  final InboundStatus? _inboundStatus;
  final OutboundStatus? _outboundStatus;
  final FlowType? _flowType;

  Color get _color {
    if (_inboundStatus != null) return _inboundStatus!.color;
    if (_outboundStatus != null) return _outboundStatus!.color;
    if (_flowType != null) return _flowType!.color;
    return Colors.grey;
  }

  String get _label {
    if (_inboundStatus != null) return _inboundStatus!.displayName;
    if (_outboundStatus != null) return _outboundStatus!.displayName;
    if (_flowType != null) return _flowType!.displayName;
    return '';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: _color.withOpacity(0.3)),
      ),
      child: Text(
        _label,
        style: TextStyle(
          color: _color,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
