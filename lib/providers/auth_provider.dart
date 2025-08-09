import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  bool isAuthenticated = false;
  bool isAdmin = false;
  String token = '';

  Future<bool> login(String email, String password) async {
    var res = await ApiService.login(email, password);
    if (res['success']) {
      token = res['token'];
      isAdmin = res['type'] == 'admin';
      isAuthenticated = true;
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', token);
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> register(String nom, String prenom, String email, String password, String type) async {
    var res = await ApiService.register(nom, prenom, email, password, type);
    return res['success'];
  }

  void logout() async {
    isAuthenticated = false;
    isAdmin = false;
    token = '';
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    notifyListeners();
  }
}