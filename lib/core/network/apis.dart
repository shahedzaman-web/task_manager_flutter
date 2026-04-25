import 'package:flutter_application_1/core/models/task_model.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class Api {
  static const String baseUrl = "http://192.168.0.104:5000/api";
  static String? _token;
  static void setToken(String? token) {
    _token = token;
  }

  static void clearToken() {
    _token = null;
  }

  static Map<String, String> get _headers => {
    "Content-Type": "application/json",
    "Accept": "application/json",
    if (_token != null) "Authorization": "Bearer $_token",
  };

  // LOGIN
  static Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) async {
    try {
      print("Attempting login with email: $email");
      final response = await http
          .post(
            Uri.parse("$baseUrl/auth/login"),
            headers: _headers,
            body: jsonEncode({"email": email, "password": password}),
          )
          .timeout(const Duration(seconds: 15));

      final data = _safeJsonDecode(response.body);
      print("Login response: $data");
      if (response.statusCode == 200 || response.statusCode == 201) {
        if (data['token'] == null) throw Exception('Token missing in response');
        _token = data['token'];
        Api.setToken(_token);
        return data;
      } else {
        throw Exception(
          data['message'] ?? 'Login failed (${response.statusCode})',
        );
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // Helper to safely decode JSON
  static dynamic _safeJsonDecode(String body) {
    if (body.isEmpty) return {};
    try {
      return jsonDecode(body);
    } catch (e) {
      throw Exception('Invalid JSON response from server');
    }
  }

  // REGISTER
  static Future<Map<String, dynamic>> register(
    String username,
    String email,
    String password,
  ) async {
    final res = await http.post(
      Uri.parse("$baseUrl/auth/register"),
      headers: _headers,
      body: jsonEncode({
        "name": username,
        "email": email,
        "password": password,
      }),
    );

    final data = jsonDecode(res.body);

    if (res.statusCode == 200 || res.statusCode == 201) {
      _token = data["token"];
      Api.setToken(_token);
      return data;
    } else {
      throw Exception("Register failed");
    }
  }

  //edit profile only avatarUri formdata
  static Future<Map<String, dynamic>> editProfile(String avatarPath) async {
    try {
      final request = http.MultipartRequest(
        'PUT',
        Uri.parse("$baseUrl/auth/update-profile"),
      );

      request.headers.addAll(_headers);

      // correct field name
      request.files.add(
        await http.MultipartFile.fromPath('avatarUrl', avatarPath),
      );

      final streamedResponse = await request.send();

      final response = await http.Response.fromStream(streamedResponse);

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return data;
      } else {
        throw Exception(data['message'] ?? "Profile update failed");
      }
    } catch (e) {
      throw Exception("Upload failed: $e");
    }
  }

  // GET TASKS
  static Future<List<TaskModel>> getTasks() async {
    final res = await http.get(Uri.parse("$baseUrl/tasks"), headers: _headers);

    if (res.statusCode == 200) {
      final List data = jsonDecode(res.body)['tasks'];

      return data.map((e) => TaskModel.fromJson(e)).toList();
    } else {
      throw Exception("Failed to load tasks");
    }
  }

  // CREATE TASK
  static Future<Map<String, dynamic>> createTask(
    String title,
    String description,
  ) async {
    final res = await http.post(
      Uri.parse("$baseUrl/tasks"),
      headers: _headers,
      body: jsonEncode({"title": title, "description": description}),
    );

    final data = jsonDecode(res.body);

    if (res.statusCode == 200 || res.statusCode == 201) {
      return data;
    } else {
      throw Exception("Create task failed");
    }
  }

  // UPDATE TASK
  static Future<Map<String, dynamic>> updateTask(
    String id,
    String status,
  ) async {
    final res = await http.patch(
      Uri.parse("$baseUrl/tasks/$id/status"),
      headers: _headers,
      body: jsonEncode({"status": status}),
    );

    final data = jsonDecode(res.body);

    if (res.statusCode == 200) {
      return data;
    } else {
      throw Exception("Update failed");
    }
  }

  // DELETE TASK
  static Future<bool> deleteTask(String id) async {
    final res = await http.delete(
      Uri.parse("$baseUrl/tasks/$id"),
      headers: _headers,
    );

    if (res.statusCode == 200) {
      return true;
    } else {
      throw Exception("Delete failed");
    }
  }
}
