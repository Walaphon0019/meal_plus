import 'package:shared_preferences/shared_preferences.dart';

class AuthStorage {
  static const _kToken = 'token';
  static const _kCustId = 'custID';

  static Future<void> saveAuth({
    required String token,
    required int custId,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kToken, token);
    await prefs.setInt(_kCustId, custId);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kToken);
  }

  static Future<int?> getCustId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_kCustId);
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kToken);
    await prefs.remove(_kCustId);
  }
}
