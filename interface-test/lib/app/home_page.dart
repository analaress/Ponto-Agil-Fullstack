import 'package:flutter/material.dart';
import 'package:interface_test/core/network/api_client.dart';
import 'package:interface_test/features/collaborators/data/repositories/collaborator_repository.dart';
import 'package:interface_test/features/collaborators/ui/screens/collaborators_page.dart';
import 'package:interface_test/features/journeys/data/repositories/work_session_repository.dart';
import 'package:interface_test/features/journeys/ui/screens/history_page.dart';
import 'package:interface_test/features/journeys/ui/screens/journey_page.dart';
import 'package:interface_test/features/reports/data/repositories/report_repository.dart';
import 'package:interface_test/features/reports/ui/screens/report_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final ApiClient _api;
  late final CollaboratorRepository _collaborators;
  late final WorkSessionRepository _sessions;
  late final ReportRepository _reports;

  _AppProfile? _profile;
  var _selectedIndex = 0;
  var _reloadToken = 0;

  @override
  void initState() {
    super.initState();
    _api = ApiClient();
    _collaborators = CollaboratorRepository(_api);
    _sessions = WorkSessionRepository(_api);
    _reports = ReportRepository(_api);
  }

  void _refreshAll() {
    setState(() => _reloadToken++);
  }

  void _enterProfile(_AppProfile profile) {
    setState(() {
      _profile = profile;
      _selectedIndex = 0;
    });
  }

  void _logout() {
    setState(() {
      _profile = null;
      _selectedIndex = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final profile = _profile;
    if (profile == null) {
      return _ProfileEntryPage(onSelect: _enterProfile);
    }

    final destinations = _destinations(profile);
    final selectedIndex = _selectedIndex.clamp(0, destinations.length - 1);
    final selectedDestination = destinations[selectedIndex];

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 900;
          if (wide) {
            return Row(
              children: [
                _SideBar(
                  profile: profile,
                  destinations: destinations,
                  selectedIndex: selectedIndex,
                  onDestinationSelected: (index) {
                    setState(() => _selectedIndex = index);
                  },
                  onLogout: _logout,
                ),
                const VerticalDivider(width: 1),
                Expanded(child: selectedDestination.page),
              ],
            );
          }

          return Scaffold(
            appBar: AppBar(
              title: Text(profile.label),
              actions: [
                TextButton.icon(
                  onPressed: _logout,
                  icon: const Icon(Icons.logout),
                  label: const Text('Sair'),
                ),
              ],
            ),
            body: selectedDestination.page,
            bottomNavigationBar: NavigationBar(
              selectedIndex: selectedIndex,
              onDestinationSelected: (index) {
                setState(() => _selectedIndex = index);
              },
              destinations: destinations
                  .map(
                    (destination) => NavigationDestination(
                      icon: Icon(destination.icon),
                      selectedIcon: Icon(destination.selectedIcon),
                      label: destination.mobileLabel,
                    ),
                  )
                  .toList(),
            ),
          );
        },
      ),
    );
  }

  List<_AppDestination> _destinations(_AppProfile profile) {
    return switch (profile) {
      _AppProfile.collaborator => [
          _AppDestination(
            label: 'Jornada',
            mobileLabel: 'Jornada',
            route: '/colaborador/jornada',
            icon: Icons.play_circle_outline,
            selectedIcon: Icons.play_circle,
            page: JourneyPage(
              collaborators: _collaborators,
              sessions: _sessions,
              reloadToken: _reloadToken,
              onChanged: _refreshAll,
            ),
          ),
          _AppDestination(
            label: 'Histórico',
            mobileLabel: 'Histórico',
            route: '/colaborador/historico',
            icon: Icons.history_outlined,
            selectedIcon: Icons.history,
            page: HistoryPage(sessions: _sessions, reloadToken: _reloadToken),
          ),
        ],
      _AppProfile.management => [
          _AppDestination(
            label: 'Colaboradores',
            mobileLabel: 'Pessoas',
            route: '/gestao/colaboradores',
            icon: Icons.groups_outlined,
            selectedIcon: Icons.groups,
            page: CollaboratorsPage(
              collaborators: _collaborators,
              reloadToken: _reloadToken,
              onChanged: _refreshAll,
            ),
          ),
          _AppDestination(
            label: 'Relatório',
            mobileLabel: 'Relatório',
            route: '/gestao/relatorio',
            icon: Icons.analytics_outlined,
            selectedIcon: Icons.analytics,
            page: ReportPage(
              reports: _reports,
              sessions: _sessions,
              collaborators: _collaborators,
              reloadToken: _reloadToken,
            ),
          ),
        ],
    };
  }
}

enum _AppProfile {
  collaborator(
    entryLabel: 'Entrar como colaborador',
    label: 'Colaborador',
    icon: Icons.person_outline,
  ),
  management(
    entryLabel: 'Entrar como gestão',
    label: 'Gestão',
    icon: Icons.admin_panel_settings_outlined,
  );

  const _AppProfile({
    required this.entryLabel,
    required this.label,
    required this.icon,
  });

  final String entryLabel;
  final String label;
  final IconData icon;
}

class _AppDestination {
  const _AppDestination({
    required this.label,
    required this.mobileLabel,
    required this.route,
    required this.icon,
    required this.selectedIcon,
    required this.page,
  });

  final String label;
  final String mobileLabel;
  final String route;
  final IconData icon;
  final IconData selectedIcon;
  final Widget page;
}

class _ProfileEntryPage extends StatelessWidget {
  const _ProfileEntryPage({required this.onSelect});

  final ValueChanged<_AppProfile> onSelect;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 920),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final compact = constraints.maxWidth < 680;
                      final cards = _AppProfile.values
                          .map(
                            (profile) => _ProfileCard(
                              profile: profile,
                              onTap: () => onSelect(profile),
                            ),
                          )
                          .toList();

                      if (compact) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final card in cards) ...[
                              card,
                              if (card != cards.last)
                                const SizedBox(height: 12),
                            ],
                          ],
                        );
                      }

                      return Row(
                        children: [
                          for (final card in cards) ...[
                            Expanded(child: card),
                            if (card != cards.last) const SizedBox(width: 16),
                          ],
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.profile,
    required this.onTap,
  });

  final _AppProfile profile;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: scheme.primaryContainer,
                child: Icon(profile.icon, color: scheme.onPrimaryContainer),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onTap,
                  icon: const Icon(Icons.login),
                  label: Text(profile.entryLabel),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SideBar extends StatelessWidget {
  const _SideBar({
    required this.profile,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.onLogout,
  });

  final _AppProfile profile;
  final List<_AppDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SizedBox(
        width: 280,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.punch_clock, size: 32),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Teste Ponto',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _ProfileBadge(profile: profile),
              const SizedBox(height: 20),
              Text(
                'Módulos',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView(
                  children: [
                    ...destinations.indexed.map(
                      (entry) {
                        final index = entry.$1;
                        final destination = entry.$2;
                        final selected = index == selectedIndex;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: ListTile(
                            selected: selected,
                            selectedTileColor:
                                Theme.of(context).colorScheme.primaryContainer,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            leading: Icon(
                              selected
                                  ? destination.selectedIcon
                                  : destination.icon,
                            ),
                            title: Text(destination.label),
                            subtitle: Text(destination.route),
                            onTap: () => onDestinationSelected(index),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              OutlinedButton.icon(
                onPressed: onLogout,
                icon: const Icon(Icons.logout),
                label: const Text('Sair'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileBadge extends StatelessWidget {
  const _ProfileBadge({required this.profile});

  final _AppProfile profile;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.primaryContainer.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: scheme.primary.withValues(alpha: 0.18)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(profile.icon, color: scheme.onPrimaryContainer),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    profile.label,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Perfil atual',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
