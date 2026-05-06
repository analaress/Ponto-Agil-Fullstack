import 'package:flutter/material.dart';
import 'package:interface_test/features/journeys/data/models/work_session.dart';
import 'package:interface_test/features/journeys/ui/widgets/activity_type_chip.dart';
import 'package:interface_test/shared/ui/section_card.dart';
import 'package:interface_test/shared/ui/status_chip.dart';
import 'package:interface_test/shared/utils/formatters.dart';

class SessionCard extends StatelessWidget {
  const SessionCard({required this.session, super.key});

  final WorkSession session;

  @override
  Widget build(BuildContext context) {
    final planned = session.activities.where((activity) => activity.isPlanned);
    final plannedDone = planned.where((activity) => activity.completed).length;
    final plannedTotal = planned.length;
    final unplannedTotal =
        session.activities.where((activity) => !activity.isPlanned).length;

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '${session.collaborator.name} - Jornada #${session.id}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              StatusChip(label: statusLabel(session.status)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${formatDateTime(session.startedAt)} - ${formatDateTime(session.endedAt)}',
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _SummaryPill(
                icon: Icons.task_alt,
                label: '$plannedDone/$plannedTotal planejadas concluídas',
              ),
              _SummaryPill(
                icon: Icons.add_task,
                label: '$unplannedTotal não planejadas',
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Atividades',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: session.activities
                .map((activity) => ActivityTypeChip(activity: activity))
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _SummaryPill extends StatelessWidget {
  const _SummaryPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16),
            const SizedBox(width: 6),
            Text(label),
          ],
        ),
      ),
    );
  }
}
