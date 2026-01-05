import 'package:toko_roti_mobile/models/produk.dart';

class Keranjang {
  final int idKeranjang;
  final int qty;
  final Produk produk; // Relasi ke data produk

  Keranjang({
    required this.idKeranjang,
    required this.qty,
    required this.produk,
  });

  factory Keranjang.fromJson(Map<String, dynamic> json) {
    return Keranjang(
      idKeranjang: json['id_keranjang'],
      qty: json['qty'],
      // Kita ambil data detail produk yang 'nempel' di JSON keranjang
      produk: Produk.fromJson(json['produk']),
    );
  }
}