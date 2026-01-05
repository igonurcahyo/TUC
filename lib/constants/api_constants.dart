class ApiConstants {
  // Base URL for TUC API
  static const String baseUrl = 'https://146.190.111.215.sslip.io';

  // Endpoints
  static const String predictEndpoint = '/predict';

  // Full URL
  static String get predictUrl => '$baseUrl$predictEndpoint';

  // Request timeout
  static const Duration requestTimeout = Duration(seconds: 10);

  // Bot User ID
  static const String botUserId = 'tuc-bot';

  // Current User ID (untuk development, nanti bisa diganti dengan real user ID)
  static const String currentUserId = 'student-1';

  // Bot Name
  static const String botName = 'TUC Assistant';

  // Welcome Message
  static const String welcomeMessage =
      'Halo! Saya TUC Assistant, asisten virtual Telkom University. '
      'Saya dapat membantu Anda dengan informasi tentang:\n\n'
      '• Jadwal kuliah\n'
      '• Tugas mata kuliah\n'
      '• Informasi dosen\n'
      '• Informasi ruangan\n\n'
      'Silakan tanyakan apa yang ingin Anda ketahui!';

  // Confidence threshold for intent recognition
  static const double confidenceThreshold = 0.65;
}
