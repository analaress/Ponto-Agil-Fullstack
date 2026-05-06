import 'package:flutter/material.dart';
import 'package:interface_test/features/journeys/data/models/work_session.dart';
import 'package:interface_test/shared/ui/status_chip.dart';
import 'package:interface_test/shared/utils/formatters.dart';

class SessionHeader extends StatelessWidget {
  const SessionHeader({required this.session, super.key});

  final WorkSession session;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context)
            .colorScheme
            .primaryContainer
            .withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            const Icon(Icons.timer_outlined),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Jornada #${session.id} iniciada em ${formatDateTime(session.startedAt)}',
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            StatusChip(label: statusLabel(session.status)),
          ],
        ),
      ),
    );
  }
}
