import 'dart:io' show Platform;

class ApiConstants {
  ApiConstants._();

  /// Android 에뮬레이터: 10.0.2.2, iOS 시뮬레이터/실기기: localhost
  static String get baseUrl {
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:8000';
    }
    return 'http://localhost:8000';
  }

  static const String kakaoAuthEndpoint = '/api/auth/kakao';
  static const String refreshEndpoint = '/api/auth/refresh';
  static const String meEndpoint = '/api/auth/me';
}
