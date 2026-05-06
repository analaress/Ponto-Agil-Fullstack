import 'package:flutter/material.dart';
import 'package:interface_test/features/journeys/data/models/activity.dart';

class ActivityTypeChip extends StatelessWidget {
  const ActivityTypeChip({required this.activity, super.key});

  final Activity activity;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final style = _styleFor(activity, scheme);

    return Chip(
      avatar: Icon(style.icon, size: 18, color: style.foreground),
      label: Text(style.label),
      backgroundColor: style.background,
      side: BorderSide(color: style.border),
      labelStyle: TextStyle(color: style.foreground),
      visualDensity: VisualDensity.compact,
    );
  }
}

class _ActivityChipStyle {
  const _ActivityChipStyle({
    required this.label,
    required this.icon,
    required this.background,
    required this.border,
    required this.foreground,
  });

  final String label;
  final IconData icon;
  final Color background;
  final Color border;
  final Color foreground;
}

_ActivityChipStyle _styleFor(Activity activity, ColorScheme scheme) {
  if (!activity.isPlanned) {
    return _ActivityChipStyle(
      label: 'Não planejada: ${activity.description}',
      icon: Icons.add_task,
      background: scheme.tertiaryContainer.withValues(alpha: 0.55),
      border: scheme.tertiary.withValues(alpha: 0.5),
      foreground: scheme.onTertiaryContainer,
    );
  }

  if (activity.completed) {
    return _ActivityChipStyle(
      label: 'Planejada concluída: ${activity.description}',
      icon: Icons.check_circle_outline,
      background: scheme.primaryContainer.withValues(alpha: 0.55),
      border: scheme.primary.withValues(alpha: 0.45),
      foreground: scheme.onPrimaryContainer,
    );
  }

  return _ActivityChipStyle(
    label: 'Planejada pendente: ${activity.description}',
    icon: Icons.radio_button_unchecked,
    background: scheme.errorContainer.withValues(alpha: 0.45),
    border: scheme.error.withValues(alpha: 0.35),
    foreground: scheme.onErrorContainer,
  );
}
