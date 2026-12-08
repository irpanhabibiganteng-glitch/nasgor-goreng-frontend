import 'package:flutter/material.dart';

class AdminPesananScreen extends StatelessWidget {
  const AdminPesananScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Pesanan Masuk'),
        backgroundColor: const Color(0xFF4E342E),
        foregroundColor: Colors.white,
      ),
      body: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.receipt_long, size: 64, color: Colors.deepOrange),
            SizedBox(height: 12),
            Text('Belum ada halaman daftar pesanan.'),
          ],
        ),
      ),
    );
  }
}
