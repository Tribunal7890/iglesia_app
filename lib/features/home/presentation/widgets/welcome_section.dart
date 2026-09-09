import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';

/// Texto de bienvenida del Home.
///
/// El mensaje vive en `AppConstants.welcomeMessage` para poder
/// cambiarlo facilmente despues sin tocar este widget.
class WelcomeSection extends StatelessWidget {
  const WelcomeSection({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        AppConstants.welcomeMessage,
        textAlign: TextAlign.center,
        style: theme.textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
