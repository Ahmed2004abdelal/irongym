import 'package:material_ui/material_ui.dart';

/// كلمة السر بتتكتب هنا. ده قفل بسيط للموظفين مش حماية حقيقية.
const reportsPassword = '1001';

/// بيرجع true لو كلمة السر صح
Future<bool> askReportsPassword(BuildContext context) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (_) => const _PasswordDialog(),
  );
  return ok ?? false;
}

class _PasswordDialog extends StatefulWidget {
  const _PasswordDialog();

  @override
  State<_PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<_PasswordDialog> {
  final _controller = TextEditingController();
  bool _wrong = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (_controller.text.trim() == reportsPassword) {
      Navigator.of(context).pop(true);
    } else {
      setState(() => _wrong = true);
      _controller.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      icon: const Icon(Icons.lock_outline, size: 48),
      title: const Text('التقارير'),
      content: SizedBox(
        width: 320,
        child: TextField(
          controller: _controller,
          autofocus: true,
          obscureText: true,
          textAlign: TextAlign.center,
          textDirection: TextDirection.ltr,
          onSubmitted: (_) => _submit(),
          onChanged: (_) {
            if (_wrong) setState(() => _wrong = false);
          },
          decoration: InputDecoration(
            labelText: 'اكتب كلمة السر',
            errorText: _wrong ? 'كلمة السر غلط' : null,
            border: const OutlineInputBorder(),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('إلغاء'),
        ),
        FilledButton(onPressed: _submit, child: const Text('دخول')),
      ],
    );
  }
}
