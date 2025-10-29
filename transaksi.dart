class Transaksi {
  final int? id;
  final int userId;
  final String tanggal;
  final int totalHarga;
  final String? latitude;
  final String? longitude;
  final String status;

  Transaksi({
    this.id,
    required this.userId,
    required this.tanggal,
    required this.totalHarga,
    this.latitude,
    this.longitude,
    required this.status,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'tanggal': tanggal,
      'total_harga': totalHarga,
      'latitude': latitude,
      'longitude': longitude,
      'status': status,
    };
  }

  factory Transaksi.fromMap(Map<String, dynamic> map) {
    return Transaksi(
      id: map['id'],
      userId: map['user_id'],
      tanggal: map['tanggal'],
      totalHarga: map['total_harga'],
      latitude: map['latitude'],
      longitude: map['longitude'],
      status: map['status'],
    );
  }
}