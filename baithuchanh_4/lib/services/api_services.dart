import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:baithuchanh_4/models/fact_model.dart';
import 'package:baithuchanh_4/models/register_model.dart';

class ApiServices {
  static const String facturl = 'https://catfact.ninja/fact';
  static const String registerUrl = 'https://reqres.in/api/register';
  static const String loginUrl = 'https://reqres.in/api/login';

  Future<String?> getRandomFact() async {
    try {
      final response = await http.get(Uri.parse(facturl));
      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        final factModel = FactModel.fromJson(jsonData);
        return factModel.fact;
      } else {
        throw Exception('Lối server: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Lỗi kết nối: $e');
    }
  }

  Future<RegisterModel> register(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse(registerUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      final jsonData = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return RegisterModel.fromJson(jsonData);
      } else {
        throw Exception(jsonData['error'] ?? 'Đăng ký thất bại');
      }
    } catch (e) {
      throw Exception('Lỗi đăng ký: $e');
    }
  }

  Future<RegisterModel> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse(loginUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      final jsonData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return RegisterModel.fromJson(jsonData);
      } else {
        throw Exception(jsonData['error'] ?? 'Đăng nhập thất bại');
      }
    } catch (e) {
      throw Exception('Lỗi đăng nhập: $e');
    }
  }
}
