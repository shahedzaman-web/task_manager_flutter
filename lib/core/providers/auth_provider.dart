import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/network/apis.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_application_1/core/models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  final _secureStorage = const FlutterSecureStorage(aOptions: AndroidOptions());

  String? token;
  UserModel? user;

  bool isLoading = true;

  bool get isLoggedIn => token != null;

  Future<void> loadAuthData() async {
    try {
      token = await _secureStorage.read(key: 'token');
      if (token != null) {
        Api.setToken(token);
      }

      final prefs = await SharedPreferences.getInstance();

      final userString = prefs.getString('user');
      if (userString != null) {
        user = UserModel.fromJson(jsonDecode(userString));
      }
    } catch (e) {
      debugPrint("Error: $e");
    } finally {
      debugPrint("Finished auth load");

      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> login(String newToken, UserModel newUser) async {
    token = newToken;
    user = newUser;

    await _secureStorage.write(key: 'token', value: newToken);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user', jsonEncode(newUser.toJson()));

    notifyListeners();
  }

  Future<void> logout() async {
    token = null;
    user = null;

    await _secureStorage.delete(key: 'token');

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user');

    notifyListeners();
  }
}
