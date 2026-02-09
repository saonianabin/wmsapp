import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ScanDialog extends StatefulWidget {
  const ScanDialog({
    super.key,
    this.title = '模拟扫码',
    this.hintText = '请输入条码/二维码',
  });

  final String title;
  final String hintText;

  @override
  State<ScanDialog> createState() => _ScanDialogState();

  static Future<String?> show(BuildContext context, {String? title, String? hintText}) {
    return showDialog<String>(
      context: context,
      builder: (context) => ScanDialog(
        title: title ?? '模拟扫码',
        hintText: hintText ?? '请输入条码/二维码',
      ),
    );
  }
}

class _ScanDialogState extends State<ScanDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.qr_code_scanner, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          Text(widget.title),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.qr_code_2,
                  size: 64,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 8),
                Text(
                  '模拟扫码模式',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            autofocus: true,
            decoration: InputDecoration(
              hintText: widget.hintText,
              prefixIcon: const Icon(Icons.barcode_reader),
              border: const OutlineInputBorder(),
            ),
            keyboardType: TextInputType.text,
            textInputAction: TextInputAction.done,
            onSubmitted: (value) {
              if (value.isNotEmpty) {
                Navigator.of(context).pop(value);
              }
            },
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
            final value = _controller.text.trim();
            if (value.isNotEmpty) {
              Navigator.of(context).pop(value);
            }
          },
          child: const Text('确认'),
        ),
      ],
    );
  }
}

class ScanResultDialog extends StatelessWidget {
  const ScanResultDialog({
    super.key,
    required this.barcode,
    this.productName,
    this.location,
    this.quantity,
    this.isFound = true,
  });

  final String barcode;
  final String? productName;
  final String? location;
  final int? quantity;
  final bool isFound;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Icon(
            isFound ? Icons.check_circle : Icons.error,
            color: isFound ? Colors.green : Colors.red,
          ),
          const SizedBox(width: 8),
            Text(isFound ? '扫码成功' : '未找到'),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoRow('条码', barcode),
          if (productName != null) ...[
            const SizedBox(height: 8),
            _buildInfoRow('产品', productName!),
          ],
          if (location != null) ...[
            const SizedBox(height: 8),
            _buildInfoRow('货位', location!),
          ],
          if (quantity != null) ...[
            const SizedBox(height: 8),
            _buildInfoRow('库存', '$quantity'),
          ],
        ],
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('确定'),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Builder(builder: (context) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 60,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey,
                  ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
        ],
      );
    });
  }
}
