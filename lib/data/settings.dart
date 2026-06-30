import 'package:shared_preferences/shared_preferences.dart';

class Settings {
  static const _kApiKey = 'bailian_api_key';
  static const _kOrgName = 'org_name';
  static const _kModel = 'bailian_model';

  static Future<String> getApiKey() async {
    final p = await SharedPreferences.getInstance();
    return p.getString(_kApiKey) ?? '';
  }

  static Future<void> setApiKey(String v) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_kApiKey, v.trim());
  }

  static Future<String> getOrgName() async {
    final p = await SharedPreferences.getInstance();
    return p.getString(_kOrgName) ?? '';
  }

  static Future<void> setOrgName(String v) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_kOrgName, v.trim());
  }

  static Future<String> getModel() async {
    final p = await SharedPreferences.getInstance();
    return p.getString(_kModel) ?? 'qwen-plus';
  }

  static Future<void> setModel(String v) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_kModel, v);
  }
}
