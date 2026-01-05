class Transaksi {
  final int idTransaksi;
  final double totalHarga;
  final String status;
  final String tanggal;

  Transaksi({
    required this.idTransaksi,
    required this.totalHarga,
    required this.status,
    required this.tanggal,
  });

  factory Transaksi.fromJson(Map<String, dynamic> json) {
    return Transaksi(
      idTransaksi: json['id_transaksi'],
      // Pastikan konversi ke double aman
      totalHarga: double.parse(json['total_harga'].toString()),
      status: json['status'],
      tanggal: json['created_at'], // Ambil tanggal pembuatan
    );
  }
}