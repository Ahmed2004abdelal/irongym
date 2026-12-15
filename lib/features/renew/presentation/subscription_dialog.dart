import 'package:material_ui/material_ui.dart';

import '../../../core/database/database.dart';
import '../../../core/utils/formatters.dart';

/// dialog العضو الجديد أو التجديد. بيرجع true لو اتحفظ.
class SubscriptionDialog extends StatefulWidget {
  const SubscriptionDialog({
    super.key,
    required this.database,
    required this.cardUid,
    this.member,
  });

  final AppDatabase database;
  final String cardUid;

  /// null يعني كارت جديد
  final Member? member;

  @override
  State<SubscriptionDialog> createState() => _SubscriptionDialogState();
}

class _SubscriptionDialogState extends State<SubscriptionDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.member?.name);
  late final _age = TextEditingController(text: widget.member?.age.toString());
  late final _phone = TextEditingController(text: widget.member?.phone);
  final _paid = TextEditingController();
  final _sessions = TextEditingController();
  final _start = TextEditingController();
  final _end = TextEditingController();
  bool _saving = false;
  bool _treadmill = false;

  /// سعر المشاية بالقروش
  static const _treadmillPiasters = 5000;

  /// المبلغ المكتوب بالقروش، أو null لو مش رقم صحيح
  int? get _basePiasters {
    final amount = double.tryParse(normalizeDigits(_paid.text));
    return amount == null || !amount.isFinite || amount < 0
        ? null
        : (amount * 100).round();
  }

  int get _totalPiasters =>
      (_basePiasters ?? 0) + (_treadmill ? _treadmillPiasters : 0);

  @override
  void dispose() {
    for (final controller in [
      _name,
      _age,
      _phone,
      _paid,
      _sessions,
      _start,
      _end,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    try {
      await widget.database.saveSubscription(
        cardUid: widget.cardUid,
        name: _name.text.trim(),
        age: int.parse(normalizeDigits(_age.text)),
        phone: normalizeDigits(_phone.text),
        paidPiasters: _totalPiasters,
        sessions: int.parse(normalizeDigits(_sessions.text)),
        start: parseDate(_start.text)!,
        end: parseDate(_end.text)!,
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      debugPrint('save failed: $error');
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('الحفظ فشل، جرّب تاني')));
    }
  }

  Future<void> _pickDate(TextEditingController controller) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: parseDate(controller.text) ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) controller.text = formatDate(picked);
  }

  String? _required(String? value) =>
      (value == null || value.trim().isEmpty) ? 'مطلوب' : null;

  String? _number(String? value, {required int min, required int max}) {
    final number = int.tryParse(normalizeDigits(value ?? ''));
    return number == null || number < min || number > max
        ? 'اكتب رقم من $min لـ $max'
        : null;
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    required FormFieldValidator<String> validator,
    bool autofocus = false,
    bool isDate = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        autofocus: autofocus,
        validator: validator,
        onFieldSubmitted: (_) => _save(),
        decoration: InputDecoration(
          labelText: label,
          hintText: isDate ? 'يوم/شهر/سنة' : null,
          border: const OutlineInputBorder(),
          suffixIcon: isDate
              ? IconButton(
                  icon: const Icon(Icons.calendar_month),
                  onPressed: () => _pickDate(controller),
                )
              : null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.member == null;

    return AlertDialog(
      title: Text(isNew ? 'عضو جديد' : 'تجديد الاشتراك'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 8),
                _field(_name, 'الاسم', validator: _required, autofocus: isNew),
                _field(
                  _age,
                  'السن',
                  validator: (v) => _number(v, min: 5, max: 100),
                ),
                _field(_phone, 'الهاتف', validator: _required),
                _field(
                  _paid,
                  'المبلغ المدفوع (ج.م)',
                  autofocus: !isNew,
                  validator: (v) {
                    final amount = double.tryParse(normalizeDigits(v ?? ''));
                    return amount == null || !amount.isFinite || amount < 0
                        ? 'اكتب مبلغ صحيح'
                        : null;
                  },
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _treadmill,
                  onChanged: (v) => setState(() => _treadmill = v ?? false),
                  title: const Text('مشاية (+50 ج.م)'),
                ),
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _paid,
                  builder: (context, _, _) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        'الإجمالي: ${formatMoney(_totalPiasters)}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
                _field(
                  _sessions,
                  'عدد الحصص',
                  validator: (v) => _number(v, min: 1, max: 1000),
                ),
                _field(
                  _start,
                  'تاريخ البدء',
                  isDate: true,
                  validator: (v) =>
                      parseDate(v ?? '') == null ? 'تاريخ غير صحيح' : null,
                ),
                _field(
                  _end,
                  'تاريخ الانتهاء',
                  isDate: true,
                  validator: (v) {
                    final end = parseDate(v ?? '');
                    if (end == null) return 'تاريخ غير صحيح';
                    final start = parseDate(_start.text);
                    return start != null && end.isBefore(start)
                        ? 'الانتهاء قبل البدء'
                        : null;
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(false),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: const Text('حفظ'),
        ),
      ],
    );
  }
}
