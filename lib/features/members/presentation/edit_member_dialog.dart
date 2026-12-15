import 'package:material_ui/material_ui.dart';

import '../../../core/database/database.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';

/// تعديل بيانات العضو، أو تغيير الكارت لو ضاع. بيرجع العضو بعد التعديل.
class EditMemberDialog extends StatefulWidget {
  const EditMemberDialog({
    super.key,
    required this.database,
    required this.member,
  });

  final AppDatabase database;
  final Member member;

  @override
  State<EditMemberDialog> createState() => _EditMemberDialogState();
}

class _EditMemberDialogState extends State<EditMemberDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.member.name);
  late final _age = TextEditingController(text: '${widget.member.age}');
  late final _phone = TextEditingController(text: widget.member.phone);
  late final _card = TextEditingController(text: widget.member.cardUid);
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _age.dispose();
    _phone.dispose();
    _card.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final updated = widget.member.copyWith(
      name: _name.text.trim(),
      age: int.parse(normalizeDigits(_age.text)),
      phone: normalizeDigits(_phone.text),
      cardUid: _card.text.trim(),
    );

    try {
      final owner = await widget.database.findByCard(updated.cardUid);
      if (owner != null && owner.id != updated.id) {
        setState(() => _error = 'الكارت ده متسجل لـ ${owner.name}');
        return;
      }
      await widget.database.updateMember(updated);
      if (mounted) Navigator.of(context).pop(updated);
    } catch (error) {
      debugPrint('update failed: $error');
      if (mounted) setState(() => _error = 'الحفظ فشل، جرّب تاني');
    }
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    FormFieldValidator<String>? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        validator:
            validator ??
            (v) => (v == null || v.trim().isEmpty) ? 'مطلوب' : null,
        onFieldSubmitted: (_) => _save(),
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('تعديل البيانات'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 8),
                _field(_name, 'الاسم'),
                _field(
                  _age,
                  'السن',
                  validator: (v) {
                    final age = int.tryParse(normalizeDigits(v ?? ''));
                    return age == null || age < 5 || age > 100
                        ? 'اكتب سن صحيح'
                        : null;
                  },
                ),
                _field(_phone, 'الهاتف'),
                _field(_card, 'رقم الكارت'),
                if (_error != null)
                  Text(
                    _error!,
                    style: const TextStyle(color: AppColors.danger),
                  ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('إلغاء'),
        ),
        FilledButton(onPressed: _save, child: const Text('حفظ')),
      ],
    );
  }
}
