import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toko_roti_mobile/models/keranjang.dart';

class KeranjangService {
  final String baseUrl = 'http://127.0.0.1:8000/api';

  // Helper untuk ambil token dari memori HP/Laptop
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  // 1. Tambah ke Keranjang
  Future<bool> addToCart(int idProduk, int qty) async {
    final token = await _getToken();

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/keranjang'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token', // Wajib bawa token
        },
        body: {'id_produk': idProduk.toString(), 'qty': qty.toString()},
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error addToCart: $e');
      return false;
    }
  }

  // 2. Ambil List Keranjang
  Future<List<Keranjang>> getKeranjang() async {
    final token = await _getToken();

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/keranjang'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final List<dynamic> listData = data['data'];
        return listData.map((json) => Keranjang.fromJson(json)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print('Error getKeranjang: $e');
      return [];
    }
  }
}