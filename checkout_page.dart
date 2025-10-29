import 'package:flutter/material.dart';
import 'package:sertifikasi/models/kue.dart';
import 'package:geolocator/geolocator.dart';
import 'package:sertifikasi/models/user.dart';
import 'package:sertifikasi/models/transaksi.dart';
import 'package:sertifikasi/models/detail_transaksi.dart';
import 'package:sertifikasi/service/database_helper.dart';
import 'struk_page.dart';

class CheckoutPage extends StatefulWidget {
  final Kue kue;
  final User user;
  const CheckoutPage({super.key, required this.kue, required this.user});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _latController = TextEditingController();
  final _longController = TextEditingController();
  int _jumlah = 1;

  final dbHelper = DatabaseHelper();

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _ambilLokasi() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      _showSnackBar('Layanan lokasi (GPS) nonaktif. Harap aktifkan.');
      return;
    }

    // Cek izin (permission)
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        _showSnackBar('Izin lokasi ditolak');
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      _showSnackBar('Izin lokasi ditolak permanen. Harap buka pengaturan aplikasi.');
      return;
    }

    try {
      _showSnackBar('Mengambil lokasi... harap tunggu...');
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _latController.text = position.latitude.toStringAsFixed(6);
        _longController.text = position.longitude.toStringAsFixed(6);
      });
    } catch (e) {
      _showSnackBar('Gagal mengambil lokasi: $e');
    }
  }

  void _pesanSekarang() async {
    // Validasi
    if (_latController.text.isEmpty || _longController.text.isEmpty) {
      _showSnackBar('Harap ambil lokasi rumah Anda terlebih dahulu!');
      return;
    }

    int totalHarga = widget.kue.harga * _jumlah;

    Transaksi transaksi = Transaksi(
      userId: widget.user.id!,
      tanggal: DateTime.now().toIso8601String(),
      totalHarga: totalHarga,
      latitude: _latController.text,
      longitude: _longController.text,
      status: 'pending',
    );

    DetailTransaksi detail = DetailTransaksi(
      transaksiId: 0,
      kueId: widget.kue.id!,
      jumlah: _jumlah,
      hargaSatuan: widget.kue.harga,
    );

    int transaksiId = await dbHelper.createTransaksi(transaksi, detail);

    if (transaksiId != 0) {
      _showSnackBar('Pemesanan berhasil!');
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => StrukPage(transaksiId: transaksiId)),
        );
      }
    } else {
      _showSnackBar('Gagal melakukan pemesanan!');
    }
  }

  @override
  Widget build(BuildContext context) {
    int totalHarga = widget.kue.harga * _jumlah;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout Pembelian'),
        backgroundColor: Colors.brown,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.kue.namaKue,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Harga Satuan: Rp ${widget.kue.harga}',
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 16),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: () {
                          if (_jumlah > 1) {
                            setState(() {
                              _jumlah--;
                            });
                          }
                        },
                      ),
                      Text(
                        '$_jumlah',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        onPressed: () {
                          setState(() {
                            _jumlah++;
                          });
                        },
                      ),
                    ],
                  ),
                  const Divider(height: 32),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total Harga:',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Rp $totalHarga',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.brown,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Lokasi Pengantaran (GPS)',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _latController,
                    readOnly: true,
                    decoration: const InputDecoration(
                      labelText: 'Latitude',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _longController,
                    readOnly: true,
                    decoration: const InputDecoration(
                      labelText: 'Longitude',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _ambilLokasi,
                    icon: const Icon(Icons.location_on),
                    label: const Text('Ambil Lokasi Rumah'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(45),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 32),

          ElevatedButton(
            onPressed: _pesanSekarang,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              backgroundColor: Colors.brown,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('Pesan Sekarang', style: TextStyle(fontSize: 18)),
          ),
        ],
      ),
    );
  }
}