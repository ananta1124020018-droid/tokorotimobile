import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:toko_roti_mobile/models/produk.dart';
import 'package:toko_roti_mobile/services/produk_services.dart';
import 'package:toko_roti_mobile/services/auth_services.dart';
import 'package:toko_roti_mobile/services/keranjang_services.dart'; // <-- Import Baru
import 'package:toko_roti_mobile/ui/pages/login_page.dart';
import 'package:toko_roti_mobile/ui/pages/keranjang_page.dart'; // <-- Import Baru
import 'package:toko_roti_mobile/ui/pages/riwayat_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Produk> _produks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchProduk();
  }

  void _fetchProduk() async {
    final produkService = ProdukService();
    final hasil = await produkService.getProduks();
    setState(() {
      _produks = hasil;
      _isLoading = false;
    });
  }

  // Fungsi Tambah ke Keranjang
  void _addToCart(int idProduk) async {
    final keranjangService = KeranjangService();
    // Default beli 1 dulu
    bool success = await keranjangService.addToCart(idProduk, 1);

    if (success) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Berhasil masuk keranjang!"),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Gagal tambah keranjang"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _handleLogout() async {
    final authService = AuthService();
    await authService.logout();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
    );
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
        title: const Text("Menu Roti"),
        backgroundColor: Colors.brown,
        foregroundColor: Colors.white,
        actions: [
          // Tombol History (Baru)
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Riwayat',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const RiwayatPage()),
              );
            },
          ),
          // Tombol Ikon Keranjang
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const KeranjangPage()),
              );
            },
          ),
          IconButton(icon: const Icon(Icons.logout), onPressed: _handleLogout),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.75,
              ),
              itemCount: _produks.length,
              itemBuilder: (context, index) {
                final produk = _produks[index];
                return Card(
                  elevation: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // BAGIAN GAMBAR
                      Expanded(
                        child: Container(
                          width: double.infinity,
                          color: Colors
                              .brown[50], // Background kalau gambar loading
                          child: produk.gambarUrl != null
                              ? Image.network(
                                  produk.gambarUrl!,
                                  fit: BoxFit
                                      .cover, // Agar gambar memenuhi kotak
                                  errorBuilder: (context, error, stackTrace) {
                                    // Jika gambar error (misal server mati), tampilkan ikon
                                    return const Icon(
                                      Icons.broken_image,
                                      color: Colors.grey,
                                    );
                                  },
                                )
                              : const Icon(
                                  Icons.bakery_dining,
                                  size: 50,
                                  color: Colors.brown,
                                ), // Fallback jika tidak ada foto
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              produk.namaProduk,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                            ),
                            Text(
                              currencyFormatter.format(produk.harga),
                              style: const TextStyle(color: Colors.orange),
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                // Panggil fungsi _addToCart saat ditekan
                                onPressed: () => _addToCart(produk.idProduk),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.brown,
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text("Beli"),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
