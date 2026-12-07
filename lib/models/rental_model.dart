class Rental {
  final int id;
  final int userId;
  final DateTime tanggalMulai;
  final DateTime tanggalSelesai;
  final double totalHarga;
  final String statusPesanan;
  final String? userName;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Rental({
    required this.id,
    required this.userId,
    required this.tanggalMulai,
    required this.tanggalSelesai,
    required this.totalHarga,
    required this.statusPesanan,
    this.userName,
    this.createdAt,
    this.updatedAt,
  });

  factory Rental.fromJson(Map<String, dynamic> json) {
    return Rental(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      tanggalMulai: DateTime.parse(json['tanggal_mulai']),
      tanggalSelesai: DateTime.parse(json['tanggal_selesai']),
      totalHarga: double.tryParse(json['total_harga'].toString()) ?? 0.0,
      statusPesanan: json['status_pesanan'] ?? 'menunggu_pembayaran',
      userName: json['user_name'],
      createdAt: json['created_at'] != null 
        ? DateTime.parse(json['created_at']) 
        : null,
      updatedAt: json['updated_at'] != null 
        ? DateTime.parse(json['updated_at']) 
        : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'tanggal_mulai': tanggalMulai.toIso8601String(),
      'tanggal_selesai': tanggalSelesai.toIso8601String(),
      'total_harga': totalHarga,
      'status_pesanan': statusPesanan,
      'user_name': userName,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  int get durasi {
    return tanggalSelesai.difference(tanggalMulai).inDays;
  }

  String get statusText {
    switch (statusPesanan) {
      case 'menunggu_pembayaran':
        return 'Menunggu Pembayaran';
      case 'menunggu_verifikasi':
        return 'Menunggu Verifikasi';
      case 'dikonfirmasi':
        return 'Dikonfirmasi';
      case 'sedang_disewa':
        return 'Sedang Disewa';
      case 'menunggu_pengembalian':
        return 'Menunggu Pengembalian';
      case 'selesai':
        return 'Selesai';
      case 'dibatalkan':
        return 'Dibatalkan';
      default:
        return statusPesanan;
    }
  }
}

class RentalDetail {
  final int id;
  final int rentalId;
  final int equipmentId;
  final int jumlah;
  final double hargaSewa;
  final double subtotal;
  final String? namaAlat;
  final String? gambarAlat;
  final DateTime? createdAt;

  RentalDetail({
    required this.id,
    required this.rentalId,
    required this.equipmentId,
    required this.jumlah,
    required this.hargaSewa,
    required this.subtotal,
    this.namaAlat,
    this.gambarAlat,
    this.createdAt,
  });

  factory RentalDetail.fromJson(Map<String, dynamic> json) {
    return RentalDetail(
      id: json['id'] ?? 0,
      rentalId: json['rental_id'] ?? 0,
      equipmentId: json['equipment_id'] ?? 0,
      jumlah: json['jumlah'] ?? 0,
      hargaSewa: double.tryParse(json['harga_sewa'].toString()) ?? 0.0,
      subtotal: double.tryParse(json['subtotal'].toString()) ?? 0.0,
      namaAlat: json['nama_alat'],
      gambarAlat: json['gambar_alat'],
      createdAt: json['created_at'] != null 
        ? DateTime.parse(json['created_at']) 
        : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'rental_id': rentalId,
      'equipment_id': equipmentId,
      'jumlah': jumlah,
      'harga_sewa': hargaSewa,
      'subtotal': subtotal,
      'nama_alat': namaAlat,
      'gambar_alat': gambarAlat,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}
