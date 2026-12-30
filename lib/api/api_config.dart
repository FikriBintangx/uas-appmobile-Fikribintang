/// Alamat backend API (notification_api).
///
/// Emulator Android: http://10.0.2.2:5001.
/// HP fisik: gunakan alamat backend development yang bisa dijangkau HP.
/// Override dengan --dart-define=API_BASE_URL=https://your-api.example.com.
class ApiConfig {
  ApiConfig._();

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:5001',
  );

  /// Batas waktu menunggu respons server.
  static const Duration timeout = Duration(seconds: 15);
}
