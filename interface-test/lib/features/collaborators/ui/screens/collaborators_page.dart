import 'package:flutter/material.dart';
import 'package:interface_test/features/collaborators/data/models/collaborator.dart';
import 'package:interface_test/features/collaborators/data/repositories/collaborator_repository.dart';
import 'package:interface_test/shared/ui/empty_state.dart';
import 'package:interface_test/shared/ui/loading_state.dart';
import 'package:interface_test/shared/ui/page_shell.dart';
import 'package:interface_test/shared/ui/section_card.dart';
import 'package:interface_test/shared/ui/status_chip.dart';
import 'package:interface_test/shared/utils/formatters.dart';

class CollaboratorsPage extends StatefulWidget {
  const CollaboratorsPage({
    required this.collaborators,
    required this.reloadToken,
    required this.onChanged,
    super.key,
  });

  final CollaboratorRepository collaborators;
  final int reloadToken;
  final VoidCallback onChanged;

  @override
  State<CollaboratorsPage> createState() => _CollaboratorsPageState();
}

class _CollaboratorsPageState extends State<CollaboratorsPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();

  List<Collaborator> _collaborators = [];
  String _role = 'COLABORADOR';
  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant CollaboratorsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reloadToken != widget.reloadToken) _load();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final collaborators = await widget.collaborators.list();
      if (!mounted) return;
      setState(() => _collaborators = collaborators);
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = error.toString());
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _create() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.collaborators.create(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        role: _role,
      );
      _nameController.clear();
      _emailController.clear();
      widget.onChanged();
      await _load();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Colaborador cadastrado.')),
        );
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = error.toString());
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PageShell(
      title: 'Colaboradores',
      subtitle: 'Cadastro e consulta para os fluxos de gestão.',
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
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Novo colaborador',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        SizedBox(
                          width: 340,
                          child: TextFormField(
                            controller: _nameController,
                            decoration: const InputDecoration(
                              labelText: 'Nome',
                              prefixIcon: Icon(Icons.badge_outlined),
                            ),
                            validator: (value) =>
                                value == null || value.trim().isEmpty
                                    ? 'Informe o nome.'
                                    : null,
                          ),
                        ),
                        SizedBox(
                          width: 340,
                          child: TextFormField(
                            controller: _emailController,
                            decoration: const InputDecoration(
                              labelText: 'E-mail',
                              prefixIcon: Icon(Icons.mail_outline),
                            ),
                            keyboardType: TextInputType.emailAddress,
                            validator: (value) {
                              final email = value?.trim() ?? '';
                              if (email.isEmpty) return 'Informe o e-mail.';
                              if (!email.contains('@')) {
                                return 'E-mail inválido.';
                              }
                              return null;
                            },
                          ),
                        ),
                        SizedBox(
                          width: 220,
                          child: DropdownButtonFormField<String>(
                            initialValue: _role,
                            decoration: const InputDecoration(
                              labelText: 'Perfil',
                              prefixIcon: Icon(Icons.manage_accounts_outlined),
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'COLABORADOR',
                                child: Text('Colaborador'),
                              ),
                              DropdownMenuItem(
                                value: 'GESTAO',
                                child: Text('Gestão'),
                              ),
                            ],
                            onChanged: _saving
                                ? null
                                : (value) {
                                    if (value != null) {
                                      setState(() => _role = value);
                                    }
                                  },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: FilledButton.icon(
                        onPressed: _saving ? null : _create,
                        icon: const Icon(Icons.add),
                        label: const Text('Cadastrar'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_collaborators.isEmpty)
              const EmptyState(message: 'Nenhum colaborador cadastrado.')
            else
              ..._collaborators.map(
                (collaborator) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SectionCard(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        child: Text(nameInitial(collaborator.name)),
                      ),
                      title: Text(collaborator.name),
                      subtitle: Text(collaborator.email),
                      trailing:
                          StatusChip(label: _roleLabel(collaborator.role)),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _roleLabel(String role) {
    return role == 'GESTAO' ? 'Gestão' : 'Colaborador';
  }
}
