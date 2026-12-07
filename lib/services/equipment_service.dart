import '../config/api_config.dart';
import '../models/equipment_model.dart';
import '../models/category_model.dart';
import 'api_service.dart';
import 'package:image_picker/image_picker.dart';

class EquipmentService {
  final ApiService _apiService = ApiService();

  // Get all equipment
  Future<List<Equipment>> getAllEquipment() async {
    try {
      final response = await _apiService.get(ApiConfig.equipment);
      
      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> data = response['data'];
        return data.map((item) => Equipment.fromJson(item)).toList();
      }
      
      return [];
    } catch (e) {
      throw Exception('Gagal mengambil data alat: $e');
    }
  }

  // Get equipment by ID
  Future<Equipment?> getEquipmentById(int id) async {
    try {
      final response = await _apiService.get(ApiConfig.equipmentById(id));
      
      if (response['success'] == true && response['data'] != null) {
        return Equipment.fromJson(response['data']);
      }
      
      return null;
    } catch (e) {
      throw Exception('Gagal mengambil detail alat: $e');
    }
  }

  // Search equipment
  Future<List<Equipment>> searchEquipment(String keyword) async {
    try {
      final response = await _apiService.get('${ApiConfig.equipment}/search?q=$keyword');
      
      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> data = response['data'];
        return data.map((item) => Equipment.fromJson(item)).toList();
      }
      
      return [];
    } catch (e) {
      throw Exception('Gagal mencari alat: $e');
    }
  }

  // Get equipment by category
  Future<List<Equipment>> getEquipmentByCategory(int categoryId) async {
    try {
      final response = await _apiService.get('${ApiConfig.equipment}/category/$categoryId');
      
      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> data = response['data'];
        return data.map((item) => Equipment.fromJson(item)).toList();
      }
      
      return [];
    } catch (e) {
      throw Exception('Gagal mengambil alat berdasarkan kategori: $e');
    }
  }

  // Create equipment (Admin only)
  Future<Equipment> createEquipment({
    required String namaAlat,
    required String deskripsi,
    required double hargaSewa,
    required int stok,
    required int kategoriId,
    XFile? gambar,
  }) async {
    try {
      if (gambar != null) {
        final response = await _apiService.postMultipart(
          ApiConfig.equipment,
          {
            'nama_alat': namaAlat,
            'deskripsi': deskripsi,
            'harga_sewa': hargaSewa.toString(),
            'stok': stok.toString(),
            'kategori_id': kategoriId.toString(),
          },
          gambar,
          fileField: 'gambar',
        );
        
        if (response['success'] == true && response['data'] != null) {
          return Equipment.fromJson(response['data']);
        }
      } else {
        final response = await _apiService.post(
          ApiConfig.equipment,
          {
            'nama_alat': namaAlat,
            'deskripsi': deskripsi,
            'harga_sewa': hargaSewa,
            'stok': stok,
            'kategori_id': kategoriId,
          },
        );
        
        if (response['success'] == true && response['data'] != null) {
          return Equipment.fromJson(response['data']);
        }
      }
      
      throw Exception('Gagal menambah alat');
    } catch (e) {
      throw Exception('Gagal menambah alat: $e');
    }
  }

  // Update equipment (Admin only)
  Future<Equipment> updateEquipment({
    required int id,
    required String namaAlat,
    required String deskripsi,
    required double hargaSewa,
    required int stok,
    required int kategoriId,
    XFile? gambar,
  }) async {
    try {
      if (gambar != null) {
        final response = await _apiService.putMultipart(
          ApiConfig.equipmentById(id),
          {
            'nama_alat': namaAlat,
            'deskripsi': deskripsi,
            'harga_sewa': hargaSewa.toString(),
            'stok': stok.toString(),
            'kategori_id': kategoriId.toString(),
          },
          gambar,
          fileField: 'gambar',
        );
        
        if (response['success'] == true && response['data'] != null) {
          return Equipment.fromJson(response['data']);
        }
      } else {
        final response = await _apiService.put(
          ApiConfig.equipmentById(id),
          {
            'nama_alat': namaAlat,
            'deskripsi': deskripsi,
            'harga_sewa': hargaSewa,
            'stok': stok,
            'kategori_id': kategoriId,
          },
        );
        
        if (response['success'] == true && response['data'] != null) {
          return Equipment.fromJson(response['data']);
        }
      }
      
      throw Exception('Gagal mengupdate alat');
    } catch (e) {
      throw Exception('Gagal mengupdate alat: $e');
    }
  }

  // Delete equipment (Admin only)
  Future<void> deleteEquipment(int id) async {
    try {
      await _apiService.delete(ApiConfig.equipmentById(id));
    } catch (e) {
      throw Exception('Gagal menghapus alat: $e');
    }
  }

  // Get all categories
  Future<List<Category>> getAllCategories() async {
    try {
      final response = await _apiService.get(ApiConfig.categories);
      
      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> data = response['data'];
        return data.map((item) => Category.fromJson(item)).toList();
      }
      
      return [];
    } catch (e) {
      throw Exception('Gagal mengambil kategori: $e');
    }
  }

  // Create category (Admin only)
  Future<Category> createCategory({
    required String namaKategori,
    String? deskripsi,
  }) async {
    try {
      final response = await _apiService.post(
        ApiConfig.categories,
        {
          'nama_kategori': namaKategori,
          if (deskripsi != null) 'deskripsi': deskripsi,
        },
      );
      
      if (response['success'] == true && response['data'] != null) {
        return Category.fromJson(response['data']);
      }
      
      throw Exception('Gagal menambah kategori');
    } catch (e) {
      throw Exception('Gagal menambah kategori: $e');
    }
  }

  // Update category (Admin only)
  Future<Category> updateCategory({
    required int id,
    required String namaKategori,
    String? deskripsi,
  }) async {
    try {
      final response = await _apiService.put(
        ApiConfig.categoryById(id),
        {
          'nama_kategori': namaKategori,
          if (deskripsi != null) 'deskripsi': deskripsi,
        },
      );
      
      if (response['success'] == true && response['data'] != null) {
        return Category.fromJson(response['data']);
      }
      
      throw Exception('Gagal mengupdate kategori');
    } catch (e) {
      throw Exception('Gagal mengupdate kategori: $e');
    }
  }

  // Delete category (Admin only)
  Future<void> deleteCategory(int id) async {
    try {
      await _apiService.delete(ApiConfig.categoryById(id));
    } catch (e) {
      throw Exception('Gagal menghapus kategori: $e');
    }
  }
}
