import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:intl/intl.dart';
import '../models/product_model.dart';

class POSPage extends StatefulWidget {
  const POSPage({super.key});

  @override
  State<POSPage> createState() => _POSPageState();
}

class _POSPageState extends State<POSPage> {
  // Keranjang Belanja
  List<CartItem> cart = [];

  final currency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  // Fungsi Menghitung Total
  double get totalTransaction {
    return cart.fold(0, (sum, item) => sum + (item.product.price * item.quantity));
  }

  // Fungsi Scan
  void _openScanner() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(title: const Text("Scan Barcode Produk")),
          body: MobileScanner(
            controller: MobileScannerController(
              detectionSpeed: DetectionSpeed.noDuplicates,
            ),
            onDetect: (capture) {
              final List<Barcode> barcodes = capture.barcodes;
              for (final barcode in barcodes) {
                if (barcode.rawValue != null) {
                  _processCode(barcode.rawValue!);
                  Navigator.pop(context); // Tutup scanner setelah dapat 1 barang
                  break;
                }
              }
            },
          ),
        ),
      ),
    );
  }

  // Logika Mencari Barang
  void _processCode(String code) {
    try {
      // Cari produk di database (storeProducts)
      final product = storeProducts.firstWhere((p) => p.code == code);

      // Cek jika sudah ada di cart
      final existingItem = cart.firstWhere((item) => item.product.code == code, orElse: () => CartItem(product: product, quantity: 0));
      if (existingItem.quantity > 0) {
        setState(() {
          existingItem.quantity++;
        });
      } else {
        setState(() {
          cart.add(CartItem(product: product));
        });
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Berhasil menambah: ${product.name}")),
      );
    } catch (e) {
      // Jika produk tidak ditemukan
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("Produk Tidak Dikenal"),
          content: Text("Kode barang '$code' tidak ada di database."),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("OK"))
          ],
        ),
      );
    }
  }

  // Fungsi Bayar
  void _payNow() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Konfirmasi Pembayaran"),
        content: Text("Total belanja ${currency.format(totalTransaction)}. Proses pembayaran?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
          TextButton(
            onPressed: () {
              setState(() {
                cart.clear();
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Transaksi Berhasil!")),
              );
            },
            child: const Text("Ya"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("KasirKita"),
        actions: [
          // Tombol Reset Keranjang
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () {
              setState(() {
                cart.clear();
              });
            },
          )
        ],
      ),
      body: Column(
        children: [
          // Bagian Total Harga
          Container(
            padding: const EdgeInsets.all(20),
            color: Colors.blueAccent,
            width: double.infinity,
            child: Column(
              children: [
                const Text("Total Transaksi", style: TextStyle(color: Colors.white)),
                Text(
                  currency.format(totalTransaction),
                  style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),

          // Bagian List Keranjang
          Expanded(
            child: cart.isEmpty
                ? const Center(child: Text("Keranjang Kosong. Scan produk!"))
                : ListView.builder(
                    itemCount: cart.length,
                    itemBuilder: (context, index) {
                      final item = cart[index];
                      return Dismissible(
                        key: Key(item.product.code),
                        direction: DismissDirection.endToStart,
                        onDismissed: (direction) {
                          setState(() {
                            cart.removeAt(index);
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text("${item.product.name} dihapus dari keranjang")),
                          );
                        },
                        background: Container(
                          color: Colors.red,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        child: ListTile(
                          leading: const Icon(Icons.shopping_bag),
                          title: Text("${item.quantity}x ${item.product.name}"),
                          subtitle: Text(item.product.code),
                          trailing: Text(currency.format(item.product.price * item.quantity)),
                        ),
                      );
                    },
                  ),
          ),

          // Tombol Bayar
          if (cart.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: ElevatedButton(
                onPressed: _payNow,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text("Bayar Sekarang", style: TextStyle(fontSize: 18)),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openScanner,
        icon: const Icon(Icons.qr_code_scanner),
        label: const Text("Scan Produk"),
        backgroundColor: Colors.blueAccent,
      ),
    );
  }
}