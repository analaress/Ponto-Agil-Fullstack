import 'package:flutter/material.dart';
import 'package:interface_test/features/journeys/data/models/work_session.dart';
import 'package:interface_test/features/journeys/data/repositories/work_session_repository.dart';
import 'package:interface_test/features/journeys/ui/widgets/session_card.dart';
import 'package:interface_test/shared/ui/empty_state.dart';
import 'package:interface_test/shared/ui/loading_state.dart';
import 'package:interface_test/shared/ui/page_shell.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({
    required this.sessions,
    required this.reloadToken,
    super.key,
  });

  final WorkSessionRepository sessions;
  final int reloadToken;

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  List<WorkSession> _sessions = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant HistoryPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reloadToken != widget.reloadToken) _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final sessions = await widget.sessions.list();
      if (!mounted) return;
      setState(() => _sessions = sessions);
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = error.toString());
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PageShell(
      title: 'Histórico',
      subtitle:
          'Consulte o que foi planejado, concluído e feito fora do planejamento.',
      actions: [
        IconButton(
          tooltip: 'Atualizar',
          onPressed: _loading ? null : _load,
          icon: const Icon(Icons.refresh),
        ),
      ],
      child: LoadingState(
        loading: _loading,
        error: _error,
        onRetry: _load,
        child: _sessions.isEmpty
            ? const EmptyState(message: 'Nenhuma jornada registrada.')
            : ListView(
                children: [
                  const _HistoryLegend(),
                  const SizedBox(height: 12),
                  ..._sessions.map(
                    (session) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: SessionCard(session: session),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _HistoryLegend extends StatelessWidget {
  const _HistoryLegend();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _LegendItem(
          color: scheme.primaryContainer,
          icon: Icons.check_circle_outline,
          label: 'Planejada concluída',
        ),
        _LegendItem(
          color: scheme.errorContainer,
          icon: Icons.radio_button_unchecked,
          label: 'Planejada pendente',
        ),
        _LegendItem(
          color: scheme.tertiaryContainer,
          icon: Icons.add_task,
          label: 'Não planejada',
        ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.color,
    required this.icon,
    required this.label,
  });

  final Color color;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 18),
      label: Text(label),
      backgroundColor: color.withValues(alpha: 0.55),
      visualDensity: VisualDensity.compact,
    );
  }
}
