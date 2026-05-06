import 'package:flutter/material.dart';
import 'package:interface_test/features/collaborators/data/models/collaborator.dart';
import 'package:interface_test/features/collaborators/data/repositories/collaborator_repository.dart';
import 'package:interface_test/features/journeys/data/models/work_session.dart';
import 'package:interface_test/features/journeys/data/repositories/work_session_repository.dart';
import 'package:interface_test/features/journeys/ui/widgets/session_header.dart';
import 'package:interface_test/shared/ui/loading_state.dart';
import 'package:interface_test/shared/ui/page_shell.dart';
import 'package:interface_test/shared/ui/section_card.dart';

class JourneyPage extends StatefulWidget {
  const JourneyPage({
    required this.collaborators,
    required this.sessions,
    required this.reloadToken,
    required this.onChanged,
    super.key,
  });

  final CollaboratorRepository collaborators;
  final WorkSessionRepository sessions;
  final int reloadToken;
  final VoidCallback onChanged;

  @override
  State<JourneyPage> createState() => _JourneyPageState();
}

class _JourneyPageState extends State<JourneyPage> {
  final _plannedController = TextEditingController();
  final _unplannedController = TextEditingController();

  List<Collaborator> _collaborators = [];
  List<WorkSession> _sessions = [];
  final List<String> _unplannedActivities = [];
  int? _selectedCollaboratorId;
  final Set<int> _completedActivityIds = {};
  bool _loading = true;
  bool _saving = false;
  String? _error;

  WorkSession? get _openSession {
    for (final session in _sessions) {
      if (session.isOpen &&
          session.collaborator.id == _selectedCollaboratorId) {
        return session;
      }
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant JourneyPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reloadToken != widget.reloadToken) _load();
  }

  @override
  void dispose() {
    _plannedController.dispose();
    _unplannedController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final collaborators = await widget.collaborators.list();
      final sessions = await widget.sessions.list();
      if (!mounted) return;
      setState(() {
        _collaborators = collaborators;
        _sessions = sessions;
        _selectedCollaboratorId ??=
            collaborators.isEmpty ? null : collaborators.first.id;
        _completedActivityIds
          ..clear()
          ..addAll(_openSession?.plannedActivities
                  .where((activity) => activity.completed)
                  .map((activity) => activity.id) ??
              []);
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

  Future<void> _checkIn() async {
    final collaboratorId = _selectedCollaboratorId;
    final activities = _splitLines(_plannedController.text);
    if (collaboratorId == null || activities.isEmpty) {
      _showMessage('Selecione um colaborador e informe atividades planejadas.');
      return;
    }

    await _runSaving(() async {
      await widget.sessions.checkIn(
        collaboratorId: collaboratorId,
        plannedActivities: activities,
      );
      _plannedController.clear();
      widget.onChanged();
      _showMessage('Jornada iniciada.');
    });
  }

  Future<void> _checkOut() async {
    final session = _openSession;
    if (session == null) return;

    await _runSaving(() async {
      await widget.sessions.checkOut(
        sessionId: session.id,
        completedPlannedActivityIds: _completedActivityIds.toList(),
        unplannedActivities: _pendingUnplannedActivities(),
      );
      _unplannedController.clear();
      _unplannedActivities.clear();
      _completedActivityIds.clear();
      widget.onChanged();
      _showMessage('Jornada encerrada.');
    });
  }

  Future<void> _runSaving(Future<void> Function() action) async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await action();
      await _load();
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = error.toString());
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  List<String> _splitLines(String value) {
    return value
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toSet()
        .toList();
  }

  List<String> _pendingUnplannedActivities() {
    return {
      ..._unplannedActivities,
      ..._splitLines(_unplannedController.text),
    }.toList();
  }

  void _addUnplannedActivity() {
    final activities = _splitLines(_unplannedController.text);
    if (activities.isEmpty) {
      _showMessage('Informe uma atividade não planejada antes de adicionar.');
      return;
    }

    setState(() {
      for (final activity in activities) {
        if (!_unplannedActivities.contains(activity)) {
          _unplannedActivities.add(activity);
        }
      }
      _unplannedController.clear();
    });
  }

  void _removeUnplannedActivity(String activity) {
    setState(() => _unplannedActivities.remove(activity));
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final openSession = _openSession;
    return PageShell(
      title: 'Jornada',
      subtitle: openSession == null
          ? 'Registre o que será planejado antes de iniciar.'
          : 'Finalize marcando o planejado concluído e adicionando o que surgiu fora do plano.',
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
        child: ListView(
          children: [
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<int>(
                    initialValue: _selectedCollaboratorId,
                    decoration: const InputDecoration(
                      labelText: 'Colaborador',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    items: _collaborators
                        .map(
                          (collaborator) => DropdownMenuItem(
                            value: collaborator.id,
                            child: Text(collaborator.name),
                          ),
                        )
                        .toList(),
                    onChanged: _saving
                        ? null
                        : (value) {
                            setState(() {
                              _selectedCollaboratorId = value;
                              _completedActivityIds.clear();
                              _unplannedActivities.clear();
                              _unplannedController.clear();
                            });
                          },
                  ),
                  const SizedBox(height: 16),
                  if (openSession == null) ...[
                    const _StepHeader(
                      icon: Icons.play_circle_outline,
                      title: 'Início da jornada',
                      description:
                          'Informe uma atividade por linha. Essas tarefas serão registradas como planejadas.',
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _plannedController,
                      minLines: 5,
                      maxLines: 8,
                      decoration: const InputDecoration(
                        labelText: 'O que você planeja fazer nesta jornada?',
                        alignLabelWithHint: true,
                        prefixIcon: Icon(Icons.task_alt),
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _saving ? null : _checkIn,
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Iniciar jornada'),
                    ),
                  ] else ...[
                    SessionHeader(session: openSession),
                    const SizedBox(height: 16),
                    const _StepHeader(
                      icon: Icons.stop_circle_outlined,
                      title: 'Encerramento da jornada',
                      description:
                          'Ao encerrar, a jornada fica salva no histórico com planejadas, concluídas e não planejadas.',
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Marque as planejadas que foram concluídas',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    ...openSession.plannedActivities.map(
                      (activity) => CheckboxListTile(
                        value: _completedActivityIds.contains(activity.id),
                        title: Text(activity.description),
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding: EdgeInsets.zero,
                        onChanged: _saving
                            ? null
                            : (checked) {
                                setState(() {
                                  if (checked ?? false) {
                                    _completedActivityIds.add(activity.id);
                                  } else {
                                    _completedActivityIds.remove(activity.id);
                                  }
                                });
                              },
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _unplannedController,
                      minLines: 2,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'O que você fez além do planejado?',
                        alignLabelWithHint: true,
                        prefixIcon: Icon(Icons.add_task),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Adicione uma atividade por vez para revisar a lista antes de encerrar.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton.icon(
                        onPressed: _saving ? null : _addUnplannedActivity,
                        icon: const Icon(Icons.add),
                        label: const Text('Adicionar não planejada'),
                      ),
                    ),
                    if (_unplannedActivities.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Text(
                        'Não planejadas adicionadas',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      ..._unplannedActivities.map(
                        (activity) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _UnplannedActivityTile(
                            description: activity,
                            onRemove: _saving
                                ? null
                                : () => _removeUnplannedActivity(activity),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _saving ? null : _checkOut,
                      icon: const Icon(Icons.stop_circle_outlined),
                      label: const Text('Encerrar jornada'),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UnplannedActivityTile extends StatelessWidget {
  const _UnplannedActivityTile({
    required this.description,
    required this.onRemove,
  });

  final String description;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.tertiaryContainer.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: scheme.tertiary.withValues(alpha: 0.35)),
      ),
      child: ListTile(
        dense: true,
        leading: Icon(Icons.add_task, color: scheme.onTertiaryContainer),
        title: Text(description),
        trailing: IconButton(
          tooltip: 'Remover',
          onPressed: onRemove,
          icon: const Icon(Icons.close),
        ),
      ),
    );
  }
}

class _StepHeader extends StatelessWidget {
  const _StepHeader({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: scheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 4),
                  Text(description),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
