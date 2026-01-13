import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../models/product_model.dart';
import 'package:intl/intl.dart';

class CatalogPage extends StatelessWidget {
  const CatalogPage({super.key});

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    return Scaffold(
      appBar: AppBar(title: const Text("Katalog Produk (Untuk Scan)")),
      body: ListView.builder(
        itemCount: storeProducts.length,
        itemBuilder: (context, index) {
          final product = storeProducts[index];
          return Card(
            margin: const EdgeInsets.all(10),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  QrImageView(
                    data: product.code,
                    size: 80,
                    version: QrVersions.auto,
                  ),
                  const SizedBox(width: 15),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      Text(product.code, style: const TextStyle(color: Colors.grey)),
                      Text(currency.format(product.price), style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                    ]
                  )
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}