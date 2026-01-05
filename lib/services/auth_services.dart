import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  // Karena kamu run di Windows, localhost '127.0.0.1' aman digunakan.
  final String baseUrl = 'http://127.0.0.1:8000/api';

  Future<bool> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        body: {
          'email': email,
          'password': password,
        },
        headers: {'Accept': 'application/json'},
      );

      // Cek di Debug Console apa respon dari server
      print('Status Code: ${response.statusCode}');
      print('Response: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        String token = data['access_token'];

        // Simpan token ke memori laptop/HP
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', token);
        
        // Simpan nama user juga biar bisa disapa nanti
        if (data['data'] != null) {
           await prefs.setString('user_name', data['data']['nama_lengkap']);
        }
        
        return true; // Login Sukses
      } else {
        return false; // Login Gagal
      }
    } catch (e) {
      print('Error Login: $e');
      return false;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }
}