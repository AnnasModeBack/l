import 'package:flutter/material.dart';

class CenterActionRow extends StatelessWidget {
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  const CenterActionRow({
    super.key,
    required this.onConfirm,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            OutlinedButton(
              onPressed: onCancel,
              child: const Text('Batal'),
            ),
            const SizedBox(width: 12),
            ElevatedButton(
              onPressed: onConfirm,
              child: const Text('Lanjut'),
            ),
          ],
        ),
      ],
    );
  }
}
