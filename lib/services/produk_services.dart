import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:toko_roti_mobile/models/produk.dart';

class ProdukService {
  // Sesuaikan dengan URL yang kamu pakai di auth_service (127.0.0.1)
  final String baseUrl = 'http://127.0.0.1:8000/api';

  Future<List<Produk>> getProduks() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/produks'));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final List<dynamic> listData = data['data'];

        // Ubah list JSON menjadi list Produk
        return listData.map((json) => Produk.fromJson(json)).toList();
      } else {
        throw Exception('Gagal ambil data');
      }
    } catch (e) {
      print('Error getProduks: $e');
      return []; // Kembalikan list kosong jika error
    }
  }
}