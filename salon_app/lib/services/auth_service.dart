import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

class AuthService extends ChangeNotifier {
  static const String baseUrl = 'https://localhost:7296/api';

  String? _token;
  String? _role;
  int? _userId;

  String? get token => _token;
  String? get role => _role;
  int? get userId => _userId;
  bool get isLoggedIn => _token != null;
  bool get isAdmin => _role == 'Admin';

  Future<Map<String, dynamic>> register(
    String firstName,
    String lastName,
    String email,
    String password,
    int roleId,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/Auth/Register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'password': password,
        'roleId': roleId,
      }),
    );

    return {'success': response.statusCode == 200, 'message': response.body};
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/Auth/Login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return {
        'success': true,
        'userId': data['userId'],
        'message': data['message'],
      };
    }

    return {'success': false, 'message': response.body};
  }

  Future<Map<String, dynamic>> verifyTwoFactor(int userId, String code) async {
    final response = await http.post(
      Uri.parse('$baseUrl/Auth/VerifyTwoFactor'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'userId': userId, 'code': code}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      _token = data['token'];
      _role = data['role'];
      _userId = data['userId'];

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', _token!);
      await prefs.setString('role', _role!);
      await prefs.setInt('userId', _userId!);

      notifyListeners();
      return {'success': true};
    }

    return {'success': false, 'message': response.body};
  }

  Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token');
    _role = prefs.getString('role');
    _userId = prefs.getInt('userId');
    notifyListeners();
  }

  Future<void> logout() async {
    _token = null;
    _role = null;
    _userId = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    notifyListeners();
  }
}
