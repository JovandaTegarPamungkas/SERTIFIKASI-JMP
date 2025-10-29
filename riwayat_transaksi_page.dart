import 'package:flutter/material.dart';
import 'package:sertifikasi/models/transaksi.dart';
import 'package:sertifikasi/models/user.dart';
import 'package:sertifikasi/service/database_helper.dart';
import 'struk_page.dart';

class RiwayatTransaksiPage extends StatefulWidget {
  final User user;
  const RiwayatTransaksiPage({super.key, required this.user});

  @override
  State<RiwayatTransaksiPage> createState() => _RiwayatTransaksiPageState();
}

class _RiwayatTransaksiPageState extends State<RiwayatTransaksiPage> {
  final dbHelper = DatabaseHelper();
  List<Transaksi> _transaksiList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _refreshTransaksiList();
  }

  void _refreshTransaksiList() async {
    setState(() { _isLoading = true; });
    final data = await dbHelper.getTransaksiByUser(widget.user.id!);
    setState(() {
      _transaksiList = data;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Transaksi'),
        backgroundColor: Colors.brown,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.brown))
          : _transaksiList.isEmpty
          ? const Center(child: Text('Anda belum memiliki riwayat transaksi.'))
          : ListView.builder(
        itemCount: _transaksiList.length,
        itemBuilder: (context, index) {
          final transaksi = _transaksiList[index];
          return Card(
            margin: const EdgeInsets.all(8.0),
            child: ListTile(
              onTap: () {
                // Pindah ke Halaman Struk
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => StrukPage(transaksiId: transaksi.id!),
                  ),
                ).then((_) => _refreshTransaksiList());
              },
              title: Text('Transaksi ID: #${transaksi.id}'),
              subtitle: Text('Total: Rp ${transaksi.totalHarga}'),
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: _getStatusColor(transaksi.status),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  transaksi.status.toUpperCase(),
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.red;
      case 'diterima':
        return Colors.blue;
      case 'dikirim':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }
}