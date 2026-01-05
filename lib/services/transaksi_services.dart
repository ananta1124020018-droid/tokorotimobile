import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toko_roti_mobile/models/transaksi.dart';

class TransaksiService {
  final String baseUrl = 'http://127.0.0.1:8000/api';

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  // Fungsi Checkout
  Future<bool> checkout() async {
    final token = await _getToken();

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/checkout'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: {
          'metode_pembayaran': 'cash', // Kita hardcode dulu
          'id_lokasi': '1', // Sesuai data dummy lokasi tadi
        },
      );

      print('Response Checkout: ${response.body}');

      if (response.statusCode == 200) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      print('Error checkout: $e');
      return false;
    }
  }

  // Fungsi Ambil Riwayat
  Future<List<Transaksi>> getHistory() async {
    final token = await _getToken();

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/transaksi'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final List<dynamic> listData = data['data'];

        return listData.map((json) => Transaksi.fromJson(json)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print('Error getHistory: $e');
      return [];
    }
  }
}