import 'package:flutter/material.dart';
import 'package:sertifikasi/models/transaksi.dart';
import 'package:sertifikasi/models/struk_detail.dart';
import 'package:sertifikasi/service/database_helper.dart';
import 'package:url_launcher/url_launcher.dart';

class StrukPage extends StatefulWidget {
  final int transaksiId;
  const StrukPage({super.key, required this.transaksiId});

  @override
  State<StrukPage> createState() => _StrukPageState();
}

class _StrukPageState extends State<StrukPage> {
  final dbHelper = DatabaseHelper();
  Transaksi? _transaksi;
  List<StrukDetailModel> _detailItems = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStrukData();
  }

  void _loadStrukData() async {
    setState(() { _isLoading = true; });

    final transaksiData = await dbHelper.getTransaksiById(widget.transaksiId);
    final detailData = await dbHelper.getDetailForStruk(widget.transaksiId);

    setState(() {
      _transaksi = transaksiData;
      _detailItems = detailData;
      _isLoading = false;
    });
  }

  Future<void> _launchGoogleMaps(String? lat, String? long, BuildContext context) async {
    if (lat == null || long == null || lat.isEmpty || long.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Koordinat lokasi tidak tersedia.')),
      );
      return;
    }

    final String geoUrl = 'geo:$lat,$long?q=$lat,$long';
    final String googleMapsUrl = 'https://www.google.com/maps/search/?api=1&query=-8.294168,114.307276$lat,$long';

    final Uri geoUri = Uri.parse(geoUrl);
    final Uri googleMapsUri = Uri.parse(googleMapsUrl);

    try {
      if (await canLaunchUrl(geoUri)) {
        await launchUrl(geoUri, mode: LaunchMode.externalApplication);
        print('Launched geo URI: $geoUri');
      }
      else if (await canLaunchUrl(googleMapsUri)) {
        await launchUrl(googleMapsUri, mode: LaunchMode.externalApplication);
        print('Launched Google Maps URI: $googleMapsUri'); // Debug
      }
      else {
        throw 'Could not launch any map URI';
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak bisa membuka aplikasi peta. Pastikan Google Maps terinstall atau coba lagi.')),
      );
      print('Error launching map: $e');
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Struk Transaksi #${widget.transaksiId}'),
        backgroundColor: Colors.brown,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.brown))
          : _transaksi == null
          ? const Center(child: Text('Gagal memuat data struk.'))
          : ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // Status
          Card(
            color: _getStatusColor(_transaksi!.status),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                'Status: ${_transaksi!.status.toUpperCase()}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Detail Pembelian:',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const Divider(height: 20),
                  ..._detailItems.map((item) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(child: Text('${item.namaKue} (x${item.jumlah})')),
                          Text('Rp ${item.hargaSatuan * item.jumlah}'),
                        ],
                      ),
                    );
                  }).toList(),
                  const Divider(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Harga:', style: TextStyle(fontWeight: FontWeight.bold)),
                      Text(
                        'Rp ${_transaksi!.totalHarga}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Detail Pengantaran:',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const Divider(height: 20),
                  Text('Tanggal: ${_transaksi!.tanggal.substring(0, 10)}'),
                  const SizedBox(height: 8),
                  Text('Latitude: ${_transaksi!.latitude ?? '-'}'),
                  const SizedBox(height: 8),
                  Text('Longitude: ${_transaksi!.longitude ?? '-'}'),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.map_outlined),
                    label: const Text('Lihat Lokasi di Peta'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(40),
                    ),
                    onPressed: () {
                      _launchGoogleMaps(_transaksi!.latitude, _transaksi!.longitude, context);
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending': return Colors.red;
      case 'diterima': return Colors.blue;
      case 'dikirim': return Colors.green;
      default: return Colors.grey;
    }
  }
}