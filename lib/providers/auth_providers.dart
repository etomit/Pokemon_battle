import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/database_helper.dart';

class AuthProvider extends ChangeNotifier {
  String? _username;
  String? get username => _username;

  /// Restaure la session enregistrée (nom d'utilisateur) au démarrage.
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _username = prefs.getString('username');
    notifyListeners();
  }

  /// Crée un compte. Renvoie `false` si le nom d'utilisateur existe déjà.
  Future<bool> signup(String username, String password) async {
    final dbHelper = DatabaseHelper.instance;
    if (await dbHelper.getUser(username) != null) {
      return false;
    }
    await dbHelper.insertAccount(username, password);
    return true;
  }

  /// Connecte l'utilisateur. Renvoie le compte, ou `null` si les identifiants
  /// sont incorrects.
  Future<Map<String, dynamic>?> login(String username, String password) async {
    final user = await DatabaseHelper.instance.getUser(username);
    if (user == null || user['password'] != password) {
      return null;
    }

    _username = user['username'];
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('username', _username!);
    notifyListeners();
    return user;
  }

  Future<void> logout() async {
    _username = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('username');
    notifyListeners();
  }
}
