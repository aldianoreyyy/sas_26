import '../config/api_config.dart';
import '../models/return_model.dart';
import 'api_service.dart';

class ReturnService {
  final ApiService _apiService = ApiService();

  // Create return (Admin)
  Future<Return> createReturn({
    required int rentalId,
    required String kondisiAlat,
    required double denda,
    String? catatan,
  }) async {
    try {
      final response = await _apiService.post(
        ApiConfig.returns,
        {
          'rental_id': rentalId,
          'kondisi_alat': kondisiAlat,
          'denda': denda,
          if (catatan != null) 'catatan': catatan,
        },
      );
      
      if (response['success'] == true && response['data'] != null) {
        return Return.fromJson(response['data']);
      }
      
      throw Exception('Gagal mencatat pengembalian');
    } catch (e) {
      throw Exception('Gagal mencatat pengembalian: $e');
    }
  }

  // Get all returns (Admin)
  Future<List<Return>> getAllReturns() async {
    try {
      final response = await _apiService.get(ApiConfig.returns);
      
      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> data = response['data'];
        return data.map((item) => Return.fromJson(item)).toList();
      }
      
      return [];
    } catch (e) {
      throw Exception('Gagal mengambil data pengembalian: $e');
    }
  }

  // Get return by rental ID
  Future<Return?> getReturnByRentalId(int rentalId) async {
    try {
      final response = await _apiService.get('${ApiConfig.returns}/rental/$rentalId');
      
      if (response['success'] == true && response['data'] != null) {
        return Return.fromJson(response['data']);
      }
      
      return null;
    } catch (e) {
      return null;
    }
  }

  // Verify return (Admin)
  Future<void> verifyReturn({
    required int id,
    required bool approve,
    String? catatan,
  }) async {
    try {
      await _apiService.put(
        ApiConfig.returnVerify(id),
        {
          'status': approve ? 'diterima' : 'ditolak',
          if (catatan != null) 'catatan': catatan,
        },
      );
    } catch (e) {
      throw Exception('Gagal memverifikasi pengembalian: $e');
    }
  }
}
