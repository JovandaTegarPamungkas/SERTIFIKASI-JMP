import 'package:flutter/material.dart';
import 'dart:io';
import 'package:sertifikasi/models/kue.dart';
import 'package:sertifikasi/service/database_helper.dart';
import 'add_kue_page.dart';

class KelolaKuePage extends StatefulWidget {
  const KelolaKuePage({super.key});

  @override
  State<KelolaKuePage> createState() => _KelolaKuePageState();
}

class _KelolaKuePageState extends State<KelolaKuePage> {
  // ... (kode _refreshKueList, _goToAddPage, _deleteKue tetap sama) ...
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

  void _goToAddPage({Kue? kue}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddKuePage(kue: kue),
      ),
    );
    _refreshKueList();
  }

  void _deleteKue(int id) async {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Hapus Data'),
          content: const Text('Apakah Anda yakin ingin menghapus kue ini?'),
          actions: [
            TextButton(
              child: const Text('Batal'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: const Text('Hapus', style: TextStyle(color: Colors.red)),
              onPressed: () async {
                await dbHelper.deleteKue(id);
                Navigator.of(context).pop();
                _refreshKueList();
              },
            ),
          ],
        );
      },
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Data Kue'),
        backgroundColor: Colors.brown,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.brown))
          : ListView.builder(
        itemCount: _kueList.length,
        itemBuilder: (context, index) {
          final kue = _kueList[index];
          return Card(
            margin: const EdgeInsets.all(8.0),
            child: ListTile(
              // 2. TAMBAHKAN 'leading' UNTUK GAMBAR
              leading: kue.imagePath != null && File(kue.imagePath!).existsSync()
                  ? ClipRRect(
                borderRadius: BorderRadius.circular(4.0),
                child: Image.file(
                  File(kue.imagePath!),
                  width: 50,
                  height: 50,
                  fit: BoxFit.cover,
                ),
              )
                  : const Icon(Icons.cake, size: 40, color: Colors.grey),
              // SELESAI
              title: Text(kue.namaKue),
              subtitle: Text('Rp ${kue.harga}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.blue),
                    onPressed: () {
                      _goToAddPage(kue: kue);
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      // 3. PASTIKAN FUNGSI DELETE DIPANGGIL
                      _deleteKue(kue.id!);
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _goToAddPage();
        },
        backgroundColor: Colors.brown,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}