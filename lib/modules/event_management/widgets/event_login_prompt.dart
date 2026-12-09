import 'package:flutter/material.dart';

import '../../../core/theme.dart';
import '../../auth/screens/login_screen.dart';

class EventLoginPrompt extends StatelessWidget {
  const EventLoginPrompt({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Masuk untuk melihat dan mengelola acara.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.inkDarker),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const LoginScreen())),
              child: const Text('Masuk'),
            ),
          ],
        ),
      ),
    );
  }
}
