import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';
import '../models/user_model.dart';
import 'api_service.dart';

class AuthService {
  final ApiService _apiService = ApiService();

  // Login
  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await _apiService.post(
      ApiConfig.login,
      {
        'email': email,
        'password': password,
      },
      useAuth: false,
    );

    if (response['success'] == true && response['data'] != null) {
      final token = response['data']['token'];
      final user = User.fromJson(response['data']['user']);

      // Simpan token dan user data
      await _apiService.saveToken(token);
      await saveUserData(user);

      return response;
    }

    throw Exception(response['message'] ?? 'Login gagal');
  }

  // Register
  Future<Map<String, dynamic>> register({
    required String nama,
    required String email,
    required String password,
    required String noHp,
    String? alamat,
  }) async {
    final response = await _apiService.post(
      ApiConfig.register,
      {
        'nama': nama,
        'email': email,
        'password': password,
        'no_hp': noHp,
        if (alamat != null) 'alamat': alamat,
      },
      useAuth: false,
    );

    return response;
  }

  // Get current user
  Future<User?> getCurrentUser() async {
    try {
      final response = await _apiService.get(ApiConfig.me);

      if (response['success'] == true && response['data'] != null) {
        final user = User.fromJson(response['data']);
        await saveUserData(user);
        return user;
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  // Save user data to local storage
  Future<void> saveUserData(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('user_id', user.id);
    await prefs.setString('user_name', user.nama);
    await prefs.setString('user_email', user.email);
    await prefs.setString('user_role', user.role);
    if (user.noHp != null) {
      await prefs.setString('user_no_hp', user.noHp!);
    }
    if (user.alamat != null) {
      await prefs.setString('user_alamat', user.alamat!);
    }
  }

  // Get user data from local storage
  Future<User?> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt('user_id');
    final nama = prefs.getString('user_name');
    final email = prefs.getString('user_email');
    final role = prefs.getString('user_role');

    if (id != null && nama != null && email != null && role != null) {
      return User(
        id: id,
        nama: nama,
        email: email,
        role: role,
        noHp: prefs.getString('user_no_hp'),
        alamat: prefs.getString('user_alamat'),
      );
    }

    return null;
  }

  // Update Profile
  Future<Map<String, dynamic>> updateProfile({
    required String nama,
    required String noHp,
    String? alamat,
  }) async {
    final response = await _apiService.put(
      '${ApiConfig.baseUrl}/auth/profile',
      {
        'nama': nama,
        'no_hp': noHp,
        'alamat': alamat,
      },
    );

    if (response['success'] == true) {
      // Update local storage
      final prefs = await SharedPreferences.getInstance();
      final userData = response['data'];
      
      await prefs.setString('user_name', userData['nama']);
      await prefs.setString('user_no_hp', userData['no_hp']);
      await prefs.setString('user_alamat', userData['alamat'] ?? '');
      
      return response;
    } else {
      throw Exception(response['message'] ?? 'Gagal mengupdate profile');
    }
  }

  // Change Password
  Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final response = await _apiService.put(
      '${ApiConfig.baseUrl}/auth/password',
      {
        'current_password': currentPassword,
        'new_password': newPassword,
        'confirm_password': confirmPassword,
      },
    );

    if (response['success'] == true) {
      return response;
    } else {
      throw Exception(response['message'] ?? 'Gagal mengubah password');
    }
  }

  // Logout
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await _apiService.removeToken();
    await prefs.remove('user_id');
    await prefs.remove('user_name');
    await prefs.remove('user_email');
    await prefs.remove('user_role');
    await prefs.remove('user_no_hp');
    await prefs.remove('user_alamat');
  }

  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    final token = await _apiService.getToken();
    return token != null;
  }

  // Check if user is admin
  Future<bool> isAdmin() async {
    final user = await getUserData();
    return user?.isAdmin ?? false;
  }
}
