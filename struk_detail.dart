class StrukDetailModel {
  final String namaKue;
  final int jumlah;
  final int hargaSatuan;

  StrukDetailModel({
    required this.namaKue,
    required this.jumlah,
    required this.hargaSatuan,
  });

  factory StrukDetailModel.fromMap(Map<String, dynamic> map) {
    return StrukDetailModel(
      namaKue: map['nama_kue'],
      jumlah: map['jumlah'],
      hargaSatuan: map['harga_satuan'],
    );
  }
}