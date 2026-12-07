class ApiConfig {
  // Base URL
  // Untuk Chrome Web: gunakan localhost
  // Untuk Android Emulator: gunakan 10.0.2.2
  // Untuk Physical Device: gunakan IP komputer (cek dengan ipconfig)
  
  static const String baseUrl = 'http://localhost:3000/api';
  
  // Alternative URLs (uncomment sesuai kebutuhan)
  // static const String baseUrl = 'http://10.0.2.2:3000/api'; // Android Emulator
  // static const String baseUrl = 'http://192.168.1.100:3000/api'; // Physical device
  
  // API Endpoints
  static const String login = '$baseUrl/auth/login';
  static const String register = '$baseUrl/auth/register';
  static const String me = '$baseUrl/auth/me';
  
  static const String equipment = '$baseUrl/equipment';
  static const String categories = '$baseUrl/categories';
  static const String rentals = '$baseUrl/rentals';
  static const String rentalDetails = '$baseUrl/rental-details';
  static const String payments = '$baseUrl/payments';
  static const String returns = '$baseUrl/returns';
  
  // Helper methods
  static String equipmentById(int id) => '$equipment/$id';
  static String categoryById(int id) => '$categories/$id';
  static String rentalById(int id) => '$rentals/$id';
  static String rentalStatus(int id) => '$rentals/$id/status';
  static String rentalDetailsByRentalId(int rentalId) => '$rentalDetails/$rentalId';
  static String paymentById(int id) => '$payments/$id';
  static String paymentVerify(int id) => '$payments/$id/verify';
  static String returnById(int id) => '$returns/$id';
  static String returnVerify(int id) => '$returns/$id/verify';
}
