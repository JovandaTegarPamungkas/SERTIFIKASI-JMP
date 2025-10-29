class DetailTransaksi {
  final int? id;
  final int transaksiId;
  final int kueId;
  final int jumlah;
  final int hargaSatuan;

  DetailTransaksi({
    this.id,
    required this.transaksiId,
    required this.kueId,
    required this.jumlah,
    required this.hargaSatuan,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'transaksi_id': transaksiId,
      'kue_id': kueId,
      'jumlah': jumlah,
      'harga_satuan': hargaSatuan,
    };
  }
}