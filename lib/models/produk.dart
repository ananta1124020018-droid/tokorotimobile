class Produk {
  final int idProduk;
  final String namaProduk;
  final double harga;
  final int stok;
  final String? deskripsi;
  final String? gambarUrl; // Field Baru

  Produk({
    required this.idProduk,
    required this.namaProduk,
    required this.harga,
    required this.stok,
    this.deskripsi,
    this.gambarUrl, // Tambahkan di constructor
  });

  factory Produk.fromJson(Map<String, dynamic> json) {
    return Produk(
      idProduk: json['id_produk'],
      namaProduk: json['nama_produk'],
      harga: double.parse(json['harga'].toString()),
      stok: json['stok_tersedia'] ?? 0,
      deskripsi: json['deskripsi'],
      // Tangkap URL dari Laravel (field virtual tadi)
      gambarUrl: json['gambar_url'], 
    );
  }
}