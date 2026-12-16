import 'package:flutter/material.dart';

import '../../../core/utils/formatters.dart';

/// بيرجع السعر الجديد بالقروش، أو null لو اتلغى
class PriceDialog extends StatefulWidget {
  const PriceDialog({super.key, this.initialPiasters});

  final int? initialPiasters;

  @override
  State<PriceDialog> createState() => _PriceDialogState();
}

class _PriceDialogState extends State<PriceDialog> {
  late final _controller = TextEditingController(
    text: widget.initialPiasters == null
        ? ''
        : '${widget.initialPiasters! / 100}'.replaceAll(RegExp(r'\.0$'), ''),
  );
  bool _wrong = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final amount = double.tryParse(normalizeDigits(_controller.text));
    // الحد الأقصى بيمنع رقم كارت يتحفظ كسعر بالغلط
    if (amount == null || !(amount > 0 && amount <= 10000)) {
      setState(() => _wrong = true);
      return;
    }
    Navigator.of(context).pop((amount * 100).round());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('سعر الحصة الفردي'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        onSubmitted: (_) => _submit(),
        decoration: InputDecoration(
          labelText: 'السعر (ج.م)',
          errorText: _wrong ? 'اكتب سعر صحيح' : null,
          border: const OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('إلغاء'),
        ),
        FilledButton(onPressed: _submit, child: const Text('حفظ')),
      ],
    );
  }
}
