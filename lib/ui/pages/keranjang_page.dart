import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:toko_roti_mobile/models/keranjang.dart';
import 'package:toko_roti_mobile/services/keranjang_services.dart';
import 'package:toko_roti_mobile/services/transaksi_services.dart';

class KeranjangPage extends StatefulWidget {
  const KeranjangPage({super.key});

  @override
  State<KeranjangPage> createState() => _KeranjangPageState();
}

class _KeranjangPageState extends State<KeranjangPage> {
  List<Keranjang> _cartItems = [];
  bool _isLoading = true;
  double _totalHarga = 0;

  @override
  void initState() {
    super.initState();
    _fetchCart();
  }

  void _fetchCart() async {
    final service = KeranjangService();
    final items = await service.getKeranjang();

    // Hitung total bayar
    double total = 0;
    for (var item in items) {
      total += (item.produk.harga * item.qty);
    }

    setState(() {
      _cartItems = items;
      _totalHarga = total;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text("Keranjang Saya"),
        backgroundColor: Colors.brown,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _cartItems.isEmpty
          ? const Center(child: Text("Keranjang masih kosong"))
          : Column(
              children: [
                // List Item
                Expanded(
                  child: ListView.builder(
                    itemCount: _cartItems.length,
                    itemBuilder: (context, index) {
                      final item = _cartItems[index];
                      return ListTile(
                        leading: Container(
                          width: 50,
                          height: 50,
                          color: Colors.brown[100],
                          child: const Icon(
                            Icons.bakery_dining,
                            color: Colors.brown,
                          ),
                        ),
                        title: Text(
                          item.produk.namaProduk,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          "${item.qty} x ${currencyFormatter.format(item.produk.harga)}",
                        ),
                        trailing: Text(
                          currencyFormatter.format(
                            item.produk.harga * item.qty,
                          ),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.brown,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                // Bagian Bawah (Total & Checkout)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 4,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Total Bayar:",
                            style: TextStyle(color: Colors.grey),
                          ),
                          Text(
                            currencyFormatter.format(_totalHarga),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.brown,
                            ),
                          ),
                        ],
                      ),
                      ElevatedButton(
                        onPressed: () async {
                          // 1. Panggil Service Checkout
                          final transaksiService = TransaksiService();
                          bool success = await transaksiService.checkout();

                          if (success) {
                            if (!mounted) return;

                            // 2. Tampilkan pesan sukses
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Checkout Berhasil!"),
                                backgroundColor: Colors.green,
                              ),
                            );

                            // 3. Refresh halaman agar keranjang jadi kosong
                            _fetchCart();
                          } else {
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Checkout Gagal"),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.brown,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text("Checkout"),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}