import 'package:image_picker/image_picker.dart';
import '../config/api_config.dart';
import '../models/payment_model.dart';
import 'api_service.dart';

class PaymentService {
  final ApiService _apiService = ApiService();

  // Create payment
  Future<Payment> createPayment({
    required int rentalId,
    required String metodePembayaran,
    required XFile buktiPembayaran,
  }) async {
    try {
      final response = await _apiService.postMultipart(
        ApiConfig.payments,
        {
          'rental_id': rentalId.toString(),
          'metode_pembayaran': metodePembayaran,
        },
        buktiPembayaran,
        fileField: 'bukti_pembayaran',
      );
      
      if (response['success'] == true && response['data'] != null) {
        return Payment.fromJson(response['data']);
      }
      
      throw Exception('Gagal upload bukti pembayaran');
    } catch (e) {
      throw Exception('Gagal upload bukti pembayaran: $e');
    }
  }

  // Get all payments (Admin)
  Future<List<Payment>> getAllPayments() async {
    try {
      final response = await _apiService.get(ApiConfig.payments);
      
      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> data = response['data'];
        return data.map((item) => Payment.fromJson(item)).toList();
      }
      
      return [];
    } catch (e) {
      throw Exception('Gagal mengambil data pembayaran: $e');
    }
  }

  // Get payment by rental ID
  Future<Payment?> getPaymentByRentalId(int rentalId) async {
    try {
      final response = await _apiService.get('${ApiConfig.payments}/rental/$rentalId');
      
      if (response['success'] == true && response['data'] != null) {
        return Payment.fromJson(response['data']);
      }
      
      return null;
    } catch (e) {
      return null;
    }
  }

  // Verify payment (Admin)
  Future<void> verifyPayment({
    required int id,
    required bool approve,
    String? catatan,
  }) async {
    try {
      await _apiService.put(
        ApiConfig.paymentVerify(id),
        {
          'status_pembayaran': approve ? 'disetujui' : 'ditolak',
          if (catatan != null) 'catatan': catatan,
        },
      );
    } catch (e) {
      throw Exception('Gagal memverifikasi pembayaran: $e');
    }
  }
}
