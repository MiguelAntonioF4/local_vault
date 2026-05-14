import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/user_profile.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _scoreController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  late Box<UserProfile> _box;

  @override
  void initState() {
    super.initState();
    _box = Hive.box<UserProfile>('users');
    _loadProfile();
  }

  void _loadProfile() {
    if (_box.isNotEmpty) {
      final profile = _box.getAt(0)!;
      _nameController.text = profile.name;
      _emailController.text = profile.email;
      _scoreController.text = profile.score.toString();
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final profile = UserProfile(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      registrationDate: DateTime.now(),
      score: int.tryParse(_scoreController.text.trim()) ?? 0,
    );

    await _box.clear();
    await _box.add(profile);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Perfil salvo no Hive!')),
      );
      setState(() {});
    }
  }

  /// LGPD — direito ao esquecimento
  Future<void> _clearProfile() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir dados?'),
        content: const Text(
          'Isso removerá permanentemente seu perfil (direito ao esquecimento — LGPD).',
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Excluir')),
        ],
      ),
    );

    if (confirm == true) {
      await _box.clear();
      _nameController.clear();
      _emailController.clear();
      _scoreController.clear();
      setState(() {});
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Dados excluídos.')),
        );
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _scoreController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Perfil do Usuário'),
        actions: [
          IconButton(
            onPressed: _clearProfile,
            icon: const Icon(Icons.delete_forever),
            tooltip: 'Excluir dados (LGPD)',
            color: Colors.red,
          ),
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: _box.listenable(),
        builder: (context, Box<UserProfile> box, _) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Exibição do perfil salvo
              if (box.isNotEmpty) ...[
                Card(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  child: ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.person)),
                    title: Text(box.getAt(0)!.name),
                    subtitle: Text(
                      '${box.getAt(0)!.email}\nPontuação: ${box.getAt(0)!.score}',
                    ),
                    isThreeLine: true,
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // Formulário
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          box.isEmpty ? 'Criar Perfil' : 'Editar Perfil',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Nome',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.badge),
                          ),
                          validator: (v) =>
                              v == null || v.isEmpty ? 'Informe o nome' : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _emailController,
                          decoration: const InputDecoration(
                            labelText: 'E-mail',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.email),
                          ),
                          keyboardType: TextInputType.emailAddress,
                          validator: (v) => v == null || !v.contains('@')
                              ? 'E-mail inválido'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _scoreController,
                          decoration: const InputDecoration(
                            labelText: 'Pontuação',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.star),
                          ),
                          keyboardType: TextInputType.number,
                          validator: (v) =>
                              v == null || v.isEmpty ? 'Informe a pontuação' : null,
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: _saveProfile,
                          icon: const Icon(Icons.save),
                          label: const Text('Salvar Perfil (Hive)'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}