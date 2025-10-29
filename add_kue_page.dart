import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sertifikasi/models/kue.dart';
import 'package:sertifikasi/service/database_helper.dart';

class AddKuePage extends StatefulWidget {
  final Kue? kue;

  const AddKuePage({super.key, this.kue});

  @override
  State<AddKuePage> createState() => _AddKuePageState();
}

class _AddKuePageState extends State<AddKuePage> {
  final _namaController = TextEditingController();
  final _hargaController = TextEditingController();
  final _deskripsiController = TextEditingController();

  XFile? _imageFile;
  final ImagePicker _picker = ImagePicker();

  final dbHelper = DatabaseHelper();
  bool _isEditMode = false;

  @override
  void initState() {
    super.initState();
    if (widget.kue != null) {
      _isEditMode = true;
      _namaController.text = widget.kue!.namaKue;
      _hargaController.text = widget.kue!.harga.toString();
      _deskripsiController.text = widget.kue!.deskripsi;
      if (widget.kue!.imagePath != null) {
        _imageFile = XFile(widget.kue!.imagePath!);
      }
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final pickedFile = await _picker.pickImage(source: source);
      if (pickedFile != null) {
        setState(() {
          _imageFile = pickedFile;
        });
      }
    } catch (e) {
      _showSnackBar('Gagal mengambil gambar: $e');
    }
  }

  void _simpanData() async {
    if (_namaController.text.isEmpty || _hargaController.text.isEmpty) {
      _showSnackBar('Nama Kue dan Harga wajib diisi!');
      return;
    }
    final harga = int.tryParse(_hargaController.text);
    if (harga == null) {
      _showSnackBar('Harga harus berupa angka!');
      return;
    }

    Kue kue = Kue(
      id: _isEditMode ? widget.kue!.id : null,
      namaKue: _namaController.text,
      harga: harga,
      deskripsi: _deskripsiController.text,
      imagePath: _imageFile?.path,
    );

    int result;
    if (_isEditMode) {
      result = await dbHelper.updateKue(kue);
    } else {
      result = await dbHelper.createKue(kue);
    }

    if (result != 0) {
      _showSnackBar(_isEditMode ? 'Data berhasil diperbarui!' : 'Data berhasil disimpan!');
      if (mounted) {
        Navigator.pop(context);
      }
    } else {
      _showSnackBar('Gagal menyimpan data!');
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Edit Kue' : 'Tambah Kue Baru'),
        backgroundColor: Colors.brown,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          GestureDetector(
            onTap: () => _pickImage(ImageSource.gallery),
            child: Container(
              height: 200,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
              ),
              child: _imageFile != null
                  ? Image.file(File(_imageFile!.path), fit: BoxFit.cover)
                  : const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_photo_alternate, size: 50, color: Colors.grey),
                    Text('Klik untuk tambah gambar'),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          TextField(
            controller: _namaController,
            decoration: const InputDecoration(
              labelText: 'Nama Kue',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _hargaController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Harga (contoh: 15000)',
              border: OutlineInputBorder(),
              prefixText: 'Rp ',
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _deskripsiController,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Deskripsi Singkat',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 32),

          ElevatedButton(
            onPressed: _simpanData,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              backgroundColor: Colors.brown,
              foregroundColor: Colors.white,
            ),
            child: const Text('Simpan Data Kue'),
          ),
        ],
      ),
    );
  }
}