class Payment {
  final int id;
  final int rentalId;
  final String metodePembayaran;
  final String? buktiPembayaran;
  final String statusPembayaran;
  final DateTime tanggalPembayaran;
  final DateTime? verifiedAt;
  final int? verifiedBy;
  final String? catatan;
  final String? userName;
  final double? totalHarga;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Payment({
    required this.id,
    required this.rentalId,
    required this.metodePembayaran,
    this.buktiPembayaran,
    required this.statusPembayaran,
    required this.tanggalPembayaran,
    this.verifiedAt,
    this.verifiedBy,
    this.catatan,
    this.userName,
    this.totalHarga,
    this.createdAt,
    this.updatedAt,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: json['id'] ?? 0,
      rentalId: json['rental_id'] ?? 0,
      metodePembayaran: json['metode_pembayaran'] ?? '',
      buktiPembayaran: json['bukti_pembayaran'],
      statusPembayaran: json['status_pembayaran'] ?? 'menunggu',
      tanggalPembayaran: DateTime.parse(json['tanggal_pembayaran']),
      verifiedAt: json['verified_at'] != null
          ? DateTime.parse(json['verified_at'])
          : null,
      verifiedBy: json['verified_by'],
      catatan: json['catatan'],
      userName: json['user_name'],
      totalHarga: json['total_harga'] == null
          ? null
          : double.tryParse(json['total_harga'].toString()),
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
      'rental_id': rentalId,
      'metode_pembayaran': metodePembayaran,
      'bukti_pembayaran': buktiPembayaran,
      'status_pembayaran': statusPembayaran,
      'tanggal_pembayaran': tanggalPembayaran.toIso8601String(),
      'verified_at': verifiedAt?.toIso8601String(),
      'verified_by': verifiedBy,
      'catatan': catatan,
      'user_name': userName,
      'total_harga': totalHarga,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  String get statusText {
    switch (statusPembayaran) {
      case 'menunggu':
        return 'Menunggu';
      case 'disetujui':
        return 'Disetujui';
      case 'ditolak':
        return 'Ditolak';
      default:
        return statusPembayaran;
    }
  }
}
