import 'package:flutter/material.dart';
import 'package:sertifikasi/models/transaksi.dart';
import 'package:sertifikasi/service/database_helper.dart';
import 'package:url_launcher/url_launcher.dart';

class KelolaTransaksiPage extends StatefulWidget {
  const KelolaTransaksiPage({super.key});

  @override
  State<KelolaTransaksiPage> createState() => _KelolaTransaksiPageState();
}

class _KelolaTransaksiPageState extends State<KelolaTransaksiPage> {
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
    final data = await dbHelper.getAllTransaksi();
    setState(() {
      _transaksiList = data;
      _isLoading = false;
    });
  }

  void _showUpdateStatusDialog(Transaksi transaksi) {
    String currentStatus = transaksi.status;
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Ubah Status Transaksi #${transaksi.id}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Status Saat Ini: $currentStatus'),
              const SizedBox(height: 16),
              if (currentStatus == 'pending')
                ElevatedButton(
                  child: const Text('Tandai "Diterima"'),
                  onPressed: () { _updateStatus(transaksi.id!, 'diterima'); },
                ),
              if (currentStatus == 'diterima')
                ElevatedButton(
                  child: const Text('Tandai "Dikirim"'),
                  onPressed: () { _updateStatus(transaksi.id!, 'dikirim'); },
                ),
              if (currentStatus == 'dikirim')
                const Text('Transaksi sudah selesai dikirim.'),
            ],
          ),
          actions: [
            TextButton(
              child: const Text('Tutup'),
              onPressed: () { Navigator.of(context).pop(); },
            ),
          ],
        );
      },
    );
  }

  void _updateStatus(int id, String status) async {
    await dbHelper.updateStatusTransaksi(id, status);
    Navigator.of(context).pop();
    _refreshTransaksiList();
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
        print('Launched Google Maps URI: $googleMapsUri');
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
        title: const Text('Kelola Transaksi'),
        backgroundColor: Colors.brown,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.brown))
          : _transaksiList.isEmpty
          ? const Center(child: Text('Belum ada transaksi.'))
          : ListView.builder(
        itemCount: _transaksiList.length,
        itemBuilder: (context, index) {
          final transaksi = _transaksiList[index];
          return Card(
            margin: const EdgeInsets.all(8.0),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('Transaksi ID: #${transaksi.id}'),
                    subtitle: Text('Total: Rp ${transaksi.totalHarga}\nTanggal: ${transaksi.tanggal.substring(0, 10)}'),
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
                  const Divider(),
                  Text(
                    'Lokasi Pembeli:',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  Text('Lat: ${transaksi.latitude ?? '-'}, Long: ${transaksi.longitude ?? '-'}'),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton.icon(
                        icon: const Icon(Icons.map, size: 18),
                        label: const Text('Lihat Peta'),
                        onPressed: () {
                          _launchGoogleMaps(transaksi.latitude, transaksi.longitude, context);
                        },
                      ),
                      const SizedBox(width: 8),
                      TextButton.icon(
                        icon: const Icon(Icons.edit_note, size: 18),
                        label: const Text('Ubah Status'),
                        onPressed: () {
                          _showUpdateStatusDialog(transaksi);
                        },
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

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending': return Colors.red;
      case 'diterima': return Colors.blue;
      case 'dikirim': return Colors.green;
      default: return Colors.grey;
    }
  }
}