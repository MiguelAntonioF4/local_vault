import 'package:shared_preferences/shared_preferences.dart';
import 'settings_service.dart';

/// Serviço de migração entre versões do app.
/// Detecta a versão salva e aplica as transformações necessárias.
class MigrationService {
  final SettingsService _settingsService;

  MigrationService(this._settingsService);

  /// Ponto de entrada — chame em main() antes de abrir telas
  Future<void> runIfNeeded() async {
    final savedVersion = await _settingsService.getSavedVersion();

    if (savedVersion < SettingsService.currentVersion) {
      await _migrate(from: savedVersion);
    }
  }

  Future<void> _migrate({required int from}) async {
    final prefs = await SharedPreferences.getInstance();

    if (from == 1) {
      await _migrateV1ToV2(prefs);
    }

    // Registra a versão atual após migrar
    await _settingsService.saveVersion(SettingsService.currentVersion);
  }

  /// Migração da versão 1 → 2:
  /// - Chave legada 'dark_mode' (bool) → nova chave 'darkMode'
  /// - Chave legada 'lang' (String) → nova chave 'language'
  /// - Chave legada 'notif' (bool) → nova chave 'notifications'
  Future<void> _migrateV1ToV2(SharedPreferences prefs) async {
    // dark_mode → darkMode
    if (prefs.containsKey('dark_mode')) {
      final value = prefs.getBool('dark_mode') ?? false;
      await prefs.setBool('darkMode', value);
      await prefs.remove('dark_mode');
    }

    // lang → language
    if (prefs.containsKey('lang')) {
      final value = prefs.getString('lang') ?? 'pt';
      await prefs.setString('language', value);
      await prefs.remove('lang');
    }

    // notif → notifications
    if (prefs.containsKey('notif')) {
      final value = prefs.getBool('notif') ?? true;
      await prefs.setBool('notifications', value);
      await prefs.remove('notif');
    }

    // ignore: avoid_print
    print('[MigrationService] Migração v1 → v2 concluída.');
  }
}