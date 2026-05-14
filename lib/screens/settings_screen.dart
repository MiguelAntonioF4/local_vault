import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/settings_service.dart';
import '../services/storage_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _storageService = StorageService();
  final _tokenController = TextEditingController();
  String? _retrievedToken;

  @override
  void dispose() {
    _tokenController.dispose();
    super.dispose();
  }

  Future<void> _saveToken() async {
    final token = _tokenController.text.trim();
    if (token.isEmpty) return;
    await _storageService.saveToken(token);
    _tokenController.clear();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Token salvo com segurança!')),
      );
    }
  }

  Future<void> _retrieveToken() async {
    final token = await _storageService.getToken();
    setState(() => _retrievedToken = token ?? '(nenhum token salvo)');
  }

  Future<void> _deleteToken() async {
    await _storageService.deleteToken();
    setState(() => _retrievedToken = null);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Token removido.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsService>();

    return Scaffold(
      appBar: AppBar(title: const Text('Configurações')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── SharedPreferences ──────────────────────────────
          _sectionHeader('Preferências do App', Icons.tune),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Modo Escuro'),
                  subtitle: const Text('SharedPreferences'),
                  secondary: const Icon(Icons.dark_mode),
                  value: settings.darkMode,
                  onChanged: settings.setDarkMode,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Notificações'),
                  subtitle: const Text('SharedPreferences'),
                  secondary: const Icon(Icons.notifications),
                  value: settings.notifications,
                  onChanged: settings.setNotifications,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.language),
                  title: const Text('Idioma'),
                  subtitle: const Text('SharedPreferences'),
                  trailing: DropdownButton<String>(
                    value: settings.language,
                    underline: const SizedBox(),
                    items: const [
                      DropdownMenuItem(value: 'pt', child: Text('Português')),
                      DropdownMenuItem(value: 'en', child: Text('English')),
                    ],
                    onChanged: (v) {
                      if (v != null) settings.setLanguage(v);
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ── flutter_secure_storage ─────────────────────────
          _sectionHeader('Token Seguro', Icons.security),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _tokenController,
                    decoration: const InputDecoration(
                      labelText: 'Token de autenticação fictício',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.vpn_key),
                    ),
                    obscureText: true,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _saveToken,
                          icon: const Icon(Icons.save),
                          label: const Text('Salvar'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _retrieveToken,
                          icon: const Icon(Icons.visibility),
                          label: const Text('Recuperar'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.outlined(
                        onPressed: _deleteToken,
                        icon: const Icon(Icons.delete_outline),
                        tooltip: 'Deletar token',
                        color: Colors.red,
                      ),
                    ],
                  ),
                  if (_retrievedToken != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Token: $_retrievedToken',
                        style: const TextStyle(fontFamily: 'monospace'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 8),
          Text(title,
              style: const TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 14)),
        ],
      ),
    );
  }
}