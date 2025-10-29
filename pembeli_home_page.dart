import 'dart:io';
import 'package:flutter/material.dart';
import 'package:sertifikasi/models/kue.dart';
import 'package:sertifikasi/models/user.dart';
import 'package:sertifikasi/service/database_helper.dart';
import 'checkout_page.dart';
import 'login_page.dart';
import 'riwayat_transaksi_page.dart';

class PembeliHomePage extends StatefulWidget {
  final User user;
  const PembeliHomePage({super.key, required this.user});

  @override
  State<PembeliHomePage> createState() => _PembeliHomePageState();
}

class _PembeliHomePageState extends State<PembeliHomePage> {
  final dbHelper = DatabaseHelper();
  List<Kue> _kueList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _refreshKueList();
  }

  void _refreshKueList() async {
    setState(() {
      _isLoading = true;
    });

    final data = await dbHelper.getAllKue();

    setState(() {
      _kueList = data;
      _isLoading = false;
    });
  }

  void _goToCheckout(Kue kue) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CheckoutPage(
            kue: kue,
            user: widget.user,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Toko Roti Bahagia'),
        backgroundColor: Colors.brown,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,

        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Riwayat Transaksi',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => RiwayatTransaksiPage(user: widget.user),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const LoginPage()),
              );
            },
          ),
        ],
      ),

      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.brown))
          : _kueList.isEmpty
          ? const Center(child: Text('Maaf, belum ada kue yang dijual.'))
          : ListView.builder(
        padding: const EdgeInsets.all(8.0),
        itemCount: _kueList.length,
        itemBuilder: (context, index) {
          final kue = _kueList[index];
          return Card(
            elevation: 3,
            margin: const EdgeInsets.symmetric(vertical: 8.0),
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  if (kue.imagePath != null && File(kue.imagePath!).existsSync())
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8.0),
                      child: Image.file(
                        File(kue.imagePath!),
                        height: 150,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    )
                  else
                    Container(
                      height: 150,
                      width: double.infinity,
                      color: Colors.grey[200],
                      child: const Icon(Icons.cake, size: 50, color: Colors.grey),
                    ),
                  const SizedBox(height: 12),

                  Text(
                    kue.namaKue,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    kue.deskripsi,
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Rp ${kue.harga}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.brown,
                        ),
                      ),

                      ElevatedButton(
                        onPressed: () {
                          _goToCheckout(kue);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.brown,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Beli'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}