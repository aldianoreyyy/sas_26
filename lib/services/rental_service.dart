import '../config/api_config.dart';
import '../models/rental_model.dart';
import 'api_service.dart';

class RentalService {
  final ApiService _apiService = ApiService();

  // Create rental
  Future<Rental> createRental({
    required DateTime tanggalMulai,
    required DateTime tanggalSelesai,
    required List<Map<String, dynamic>> items, // [{equipment_id, jumlah, harga_sewa}]
  }) async {
    try {
      final response = await _apiService.post(
        ApiConfig.rentals,
        {
          'tanggal_mulai': tanggalMulai.toIso8601String().split('T')[0],
          'tanggal_selesai': tanggalSelesai.toIso8601String().split('T')[0],
          'items': items,
        },
      );
      
      if (response['success'] == true && response['data'] != null) {
        return Rental.fromJson(response['data']);
      }
      
      throw Exception('Gagal membuat pesanan');
    } catch (e) {
      throw Exception('Gagal membuat pesanan: $e');
    }
  }

  // Get all rentals (Admin)
  Future<List<Rental>> getAllRentals() async {
    try {
      final response = await _apiService.get(ApiConfig.rentals);
      
      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> data = response['data'];
        return data.map((item) => Rental.fromJson(item)).toList();
      }
      
      return [];
    } catch (e) {
      throw Exception('Gagal mengambil data penyewaan: $e');
    }
  }

  // Get user rentals (Customer)
  Future<List<Rental>> getUserRentals() async {
    try {
      final response = await _apiService.get('${ApiConfig.rentals}/user');
      
      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> data = response['data'];
        return data.map((item) => Rental.fromJson(item)).toList();
      }
      
      return [];
    } catch (e) {
      throw Exception('Gagal mengambil riwayat pesanan: $e');
    }
  }

  // Get rental by ID
  Future<Rental?> getRentalById(int id) async {
    try {
      final response = await _apiService.get(ApiConfig.rentalById(id));
      
      if (response['success'] == true && response['data'] != null) {
        return Rental.fromJson(response['data']);
      }
      
      return null;
    } catch (e) {
      throw Exception('Gagal mengambil detail pesanan: $e');
    }
  }

  // Get rental details
  Future<List<RentalDetail>> getRentalDetails(int rentalId) async {
    try {
      final response = await _apiService.get(
        '${ApiConfig.rentalDetails}?rental_id=$rentalId',
      );
      
      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> data = response['data'];
        return data.map((item) => RentalDetail.fromJson(item)).toList();
      }
      
      return [];
    } catch (e) {
      throw Exception('Gagal mengambil detail item: $e');
    }
  }

  // Update rental status (Admin)
  Future<void> updateRentalStatus(int id, String status) async {
    try {
      await _apiService.put(
        ApiConfig.rentalStatus(id),
        {'status_pesanan': status},
      );
    } catch (e) {
      throw Exception('Gagal mengupdate status: $e');
    }
  }

  // Cancel rental (Customer)
  Future<void> cancelRental(int id) async {
    try {
      await _apiService.put(
        ApiConfig.rentalStatus(id),
        {'status_pesanan': 'dibatalkan'},
      );
    } catch (e) {
      throw Exception('Gagal membatalkan pesanan: $e');
    }
  }
}
