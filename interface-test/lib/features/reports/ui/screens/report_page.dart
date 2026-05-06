import 'package:flutter/material.dart';
import 'package:interface_test/features/collaborators/data/models/collaborator.dart';
import 'package:interface_test/features/collaborators/data/repositories/collaborator_repository.dart';
import 'package:interface_test/features/journeys/data/models/work_session.dart';
import 'package:interface_test/features/journeys/data/repositories/work_session_repository.dart';
import 'package:interface_test/features/reports/data/models/report.dart';
import 'package:interface_test/features/reports/data/repositories/report_repository.dart';
import 'package:interface_test/shared/ui/empty_state.dart';
import 'package:interface_test/shared/ui/loading_state.dart';
import 'package:interface_test/shared/ui/metric_card.dart';
import 'package:interface_test/shared/ui/page_shell.dart';
import 'package:interface_test/shared/ui/section_card.dart';

class ReportPage extends StatefulWidget {
  const ReportPage({
    required this.reports,
    required this.sessions,
    required this.collaborators,
    required this.reloadToken,
    super.key,
  });

  final ReportRepository reports;
  final WorkSessionRepository sessions;
  final CollaboratorRepository collaborators;
  final int reloadToken;

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  Report? _report;
  List<Collaborator> _collaborators = [];
  List<WorkSession> _sessions = [];
  int? _selectedCollaboratorId;
  _ReportPeriod _period = _ReportPeriod.all;
  _ReportActivityType _activityType = _ReportActivityType.all;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant ReportPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reloadToken != widget.reloadToken) _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final report = await widget.reports.consolidated();
      final collaborators = await widget.collaborators.list();
      final sessions = await widget.sessions.list();
      if (!mounted) return;
      setState(() {
        _report = report;
        _collaborators = collaborators;
        _sessions = sessions;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = error.toString());
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  bool get _hasFilters {
    return _selectedCollaboratorId != null ||
        _period != _ReportPeriod.all ||
        _activityType != _ReportActivityType.all;
  }

  Report? get _visibleReport {
    if (!_hasFilters) return _report;

    final now = DateTime.now();
    final filteredSessions = _sessions.where((session) {
      if (_selectedCollaboratorId != null &&
          session.collaborator.id != _selectedCollaboratorId) {
        return false;
      }

      final periodStart = _period.startFrom(now);
      final referenceDate = session.endedAt ?? session.startedAt;
      if (periodStart != null &&
          (referenceDate == null || referenceDate.isBefore(periodStart))) {
        return false;
      }

      if (_activityType == _ReportActivityType.planned) {
        return session.activities.any((activity) => activity.isPlanned);
      }
      if (_activityType == _ReportActivityType.unplanned) {
        return session.activities.any((activity) => !activity.isPlanned);
      }
      return true;
    }).toList();

    return Report.fromSessions(
      filteredSessions,
      includePlanned: _activityType != _ReportActivityType.unplanned,
      includeUnplanned: _activityType != _ReportActivityType.planned,
    );
  }

  void _clearFilters() {
    setState(() {
      _selectedCollaboratorId = null;
      _period = _ReportPeriod.all;
      _activityType = _ReportActivityType.all;
    });
  }

  @override
  Widget build(BuildContext context) {
    final report = _visibleReport;
    return PageShell(
      title: 'Relatório',
      subtitle: 'Consolidado geral das jornadas encerradas.',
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
        child: report == null
            ? const EmptyState(message: 'Relatório indisponível.')
            : ListView(
                children: [
                  SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Filtros',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            SizedBox(
                              width: 280,
                              child: DropdownButtonFormField<int?>(
                                key: ValueKey(_selectedCollaboratorId),
                                initialValue: _selectedCollaboratorId,
                                decoration: const InputDecoration(
                                  labelText: 'Visão',
                                  prefixIcon: Icon(Icons.manage_accounts),
                                ),
                                items: [
                                  const DropdownMenuItem<int?>(
                                    child: Text('Gestão geral'),
                                  ),
                                  ..._collaborators.map(
                                    (collaborator) => DropdownMenuItem<int?>(
                                      value: collaborator.id,
                                      child: Text(collaborator.name),
                                    ),
                                  ),
                                ],
                                onChanged: (value) {
                                  setState(() {
                                    _selectedCollaboratorId = value;
                                  });
                                },
                              ),
                            ),
                            SizedBox(
                              width: 220,
                              child: DropdownButtonFormField<_ReportPeriod>(
                                key: ValueKey(_period),
                                initialValue: _period,
                                decoration: const InputDecoration(
                                  labelText: 'Período',
                                  prefixIcon: Icon(Icons.schedule),
                                ),
                                items: _ReportPeriod.values
                                    .map(
                                      (period) => DropdownMenuItem(
                                        value: period,
                                        child: Text(period.label),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (value) {
                                  if (value == null) return;
                                  setState(() => _period = value);
                                },
                              ),
                            ),
                            SizedBox(
                              width: 230,
                              child:
                                  DropdownButtonFormField<_ReportActivityType>(
                                key: ValueKey(_activityType),
                                initialValue: _activityType,
                                decoration: const InputDecoration(
                                  labelText: 'Tipo de atividade',
                                  prefixIcon: Icon(Icons.category_outlined),
                                ),
                                items: _ReportActivityType.values
                                    .map(
                                      (type) => DropdownMenuItem(
                                        value: type,
                                        child: Text(type.label),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (value) {
                                  if (value == null) return;
                                  setState(() => _activityType = value);
                                },
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: _hasFilters ? _clearFilters : null,
                              icon: const Icon(Icons.filter_alt_off),
                              label: const Text('Limpar filtros'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _hasFilters
                              ? 'Exibindo relatório filtrado.'
                              : 'Exibindo todos os colaboradores e todo o período.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  GridView(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 300,
                      mainAxisExtent: 190,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    children: [
                      MetricCard(
                        icon: Icons.schedule,
                        label: 'Horas trabalhadas',
                        value: report.totalWorkedHours.toStringAsFixed(2),
                        helper: 'Soma das jornadas encerradas.',
                      ),
                      MetricCard(
                        icon: Icons.fact_check_outlined,
                        label: 'Planejadas',
                        value: report.plannedActivities.toString(),
                        helper: 'Atividades informadas no início da jornada.',
                      ),
                      MetricCard(
                        icon: Icons.checklist,
                        label: 'Planejadas concluídas',
                        value: report.completedPlannedActivities.toString(),
                        helper: 'Planejadas marcadas no encerramento.',
                      ),
                      MetricCard(
                        icon: Icons.done_all,
                        label: 'Realizadas',
                        value: report.completedActivities.toString(),
                        helper: 'Planejadas concluídas + não planejadas.',
                      ),
                      MetricCard(
                        icon: Icons.add_task,
                        label: 'Não planejadas',
                        value: report.unplannedActivities.toString(),
                        helper: 'Atividades adicionadas no encerramento.',
                      ),
                      MetricCard(
                        icon: Icons.track_changes,
                        label: 'Aderência',
                        value:
                            '${report.adherencePercentage.toStringAsFixed(2)}%',
                        helper:
                            'Calculada por planejadas concluídas / planejadas x 100.',
                      ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}

enum _ReportPeriod {
  all('Todo o período'),
  last3Hours('Últimas 3 horas'),
  last24Hours('Últimas 24 horas'),
  last7Days('Últimos 7 dias');

  const _ReportPeriod(this.label);

  final String label;

  DateTime? startFrom(DateTime now) {
    return switch (this) {
      _ReportPeriod.all => null,
      _ReportPeriod.last3Hours => now.subtract(const Duration(hours: 3)),
      _ReportPeriod.last24Hours => now.subtract(const Duration(hours: 24)),
      _ReportPeriod.last7Days => now.subtract(const Duration(days: 7)),
    };
  }
}

enum _ReportActivityType {
  all('Todos os tipos'),
  planned('Planejadas'),
  unplanned('Não planejadas');

  const _ReportActivityType(this.label);

  final String label;
}
