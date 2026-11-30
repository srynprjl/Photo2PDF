import 'package:material_ui/material_ui.dart';

import '../services/update_check.dart';

/// One line saying a newer release exists, with a way to get it and a way to
/// stop hearing about it.
class UpdateBanner extends StatelessWidget {
  const UpdateBanner({
    required this.release,
    required this.onOpen,
    required this.onDismiss,
    super.key,
  });

  final AppRelease release;
  final VoidCallback onOpen;

  /// Remembers this version as seen, so the banner stays away.
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Card(
      color: scheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
        child: Row(
          children: <Widget>[
            Icon(Icons.system_update_alt, color: scheme.onSecondaryContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    'Version ${release.version} is out',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: scheme.onSecondaryContainer,
                    ),
                  ),
                  Text(
                    'You have ${release.currentVersion}.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSecondaryContainer,
                    ),
                  ),
                ],
              ),
            ),
            TextButton(onPressed: onOpen, child: const Text('Get it')),
            IconButton(
              tooltip: 'Not now',
              visualDensity: VisualDensity.compact,
              onPressed: onDismiss,
              icon: Icon(Icons.close, color: scheme.onSecondaryContainer),
            ),
          ],
        ),
      ),
    );
  }
}
