class Kue {
  final int? id;
  final String namaKue;
  final int harga;
  final String deskripsi;
  final String? imagePath;

  Kue({
    this.id,
    required this.namaKue,
    required this.harga,
    required this.deskripsi,
    this.imagePath,
  });

  factory Kue.fromMap(Map<String, dynamic> map) {
    return Kue(
      id: map['id'],
      namaKue: map['nama_kue'],
      harga: map['harga'],
      deskripsi: map['deskripsi'],
      imagePath: map['image_path'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama_kue': namaKue,
      'harga': harga,
      'deskripsi': deskripsi,
      'image_path': imagePath,
    };
  }
}