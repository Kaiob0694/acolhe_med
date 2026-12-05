import 'package:flutter/material.dart';

import '../../core/constants/app_strings.dart';

/// Pergunta o nome de quem está usando a pulseira (depois do número de
/// atendimento ou do QR code). Devolve o nome já limpo, ou `null` se cancelar.
class NameDialog extends StatefulWidget {
  const NameDialog({super.key});

  static Future<String?> show(BuildContext context) => showDialog<String>(
        context: context,
        barrierDismissible: false,
        builder: (_) => const NameDialog(),
      );

  @override
  State<NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<NameDialog> {
  final _name = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _confirm() {
    final name = _name.text.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (name.length < 2) {
      setState(() => _error = AppStrings.nameRequired);
      return;
    }
    Navigator.pop(context, name);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(AppStrings.nameTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(AppStrings.nameMessage),
          const SizedBox(height: 12),
          TextField(
            controller: _name,
            autofocus: true,
            maxLength: 40,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            onSubmitted: (_) => _confirm(),
            decoration: InputDecoration(
              hintText: AppStrings.nameHint,
              errorText: _error,
              counterText: '',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(AppStrings.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(110, 44)),
          onPressed: _confirm,
          child: const Text(AppStrings.continueLabel),
        ),
      ],
    );
  }
}
