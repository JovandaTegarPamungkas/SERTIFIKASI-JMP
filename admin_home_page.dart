import 'package:flutter/material.dart';
import 'kelola_kue_page.dart';
import 'kelola_transaksi_page.dart';
import 'login_page.dart';

class AdminHomePage extends StatelessWidget {
  const AdminHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Admin'),
        backgroundColor: Colors.brown,
        foregroundColor: Colors.white,
      ),
      body: GridView.count(
        padding: const EdgeInsets.all(16.0),
        crossAxisCount: 2,
        crossAxisSpacing: 16.0,
        mainAxisSpacing: 16.0,
        children: [
          _buildMenuCard(
            context: context,
            icon: Icons.cake,
            title: 'Kelola Kue',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const KelolaKuePage()),
              );
            },
          ),

          _buildMenuCard(
            context: context,
            icon: Icons.receipt_long,
            title: 'Lihat Transaksi',
            onTap: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const KelolaTransaksiPage()),
              );
            },
          ),

          _buildMenuCard(
            context: context,
            icon: Icons.logout,
            title: 'Logout',
            onTap: () {
              Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginPage()),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 50, color: Colors.brown),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}