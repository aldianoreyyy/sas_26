class Return {
  final int id;
  final int rentalId;
  final DateTime tanggalPengembalian;
  final String kondisiAlat;
  final double denda;
  final String? catatan;
  final int? verifiedBy;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Return({
    required this.id,
    required this.rentalId,
    required this.tanggalPengembalian,
    required this.kondisiAlat,
    required this.denda,
    this.catatan,
    this.verifiedBy,
    required this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory Return.fromJson(Map<String, dynamic> json) {
    return Return(
      id: json['id'] ?? 0,
      rentalId: json['rental_id'] ?? 0,
      tanggalPengembalian: DateTime.parse(json['tanggal_pengembalian']),
      kondisiAlat: json['kondisi_alat'] ?? '',
      denda: double.tryParse(json['denda'].toString()) ?? 0.0,
      catatan: json['catatan'],
      verifiedBy: json['verified_by'],
      status: json['status'] ?? 'menunggu_verifikasi',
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
      'tanggal_pengembalian': tanggalPengembalian.toIso8601String(),
      'kondisi_alat': kondisiAlat,
      'denda': denda,
      'catatan': catatan,
      'verified_by': verifiedBy,
      'status': status,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  String get statusText {
    switch (status) {
      case 'menunggu_verifikasi':
        return 'Menunggu Verifikasi';
      case 'diterima':
        return 'Diterima';
      case 'ditolak':
        return 'Ditolak';
      default:
        return status;
    }
  }
}
