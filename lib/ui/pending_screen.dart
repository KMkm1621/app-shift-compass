import 'package:flutter/material.dart';

import '../theme/app_chrome.dart';

/// "Coming up next": the route of a screen that is not written yet.
class PendingScreen extends StatelessWidget {
  const PendingScreen({super.key, this.title = 'Coming up next'});

  final String title;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ChromeScope(
      top: scheme.surface,
      bottom: scheme.surface,
      child: Scaffold(
        backgroundColor: scheme.surface,
        body: Center(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ),
      ),
    );
  }
}
