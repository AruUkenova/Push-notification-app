import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class InstallationService {
  static const _installationIdKey = 'installation_id';
  final _uuid = const Uuid();

  Future<String> getInstallationId() async {
    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getString(_installationIdKey);
    if (existing != null) return existing;

    final id = _uuid.v4();
    await prefs.setString(_installationIdKey, id);
    return id;
  }
}