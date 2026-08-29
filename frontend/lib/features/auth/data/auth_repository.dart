import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:kakao_flutter_sdk_user/kakao_flutter_sdk_user.dart' as kakao;

import '../../../shared/constants/api_constants.dart';

class AuthRepository {
  final Dio _dio;
  final FlutterSecureStorage _secureStorage;

  static const _accessTokenKey = 'access_token';
  static const _refreshTokenKey = 'refresh_token';

  AuthRepository({
    Dio? dio,
    FlutterSecureStorage? secureStorage,
  })  : _dio = dio ?? Dio(BaseOptions(baseUrl: ApiConstants.baseUrl)),
        _secureStorage = secureStorage ?? const FlutterSecureStorage();

  /// Login with Kakao SDK and exchange token with backend
  Future<kakao.User> loginWithKakao() async {
    // Get Kakao access token
    kakao.OAuthToken oauthToken;
    if (await kakao.isKakaoTalkInstalled()) {
      oauthToken = await kakao.UserApi.instance.loginWithKakaoTalk();
    } else {
      oauthToken = await kakao.UserApi.instance.loginWithKakaoAccount();
    }

    // Send Kakao access token to backend to get JWT
    final response = await _dio.post(
      ApiConstants.kakaoAuthEndpoint,
      data: {'access_token': oauthToken.accessToken},
    );

    final accessToken = response.data['access_token'] as String;
    final refreshToken = response.data['refresh_token'] as String;

    // Store JWT tokens
    await _secureStorage.write(key: _accessTokenKey, value: accessToken);
    await _secureStorage.write(key: _refreshTokenKey, value: refreshToken);

    // Get Kakao user info
    final user = await kakao.UserApi.instance.me();
    return user;
  }

  /// Check if user has stored tokens (auto-login check)
  Future<bool> hasValidToken() async {
    final token = await _secureStorage.read(key: _accessTokenKey);
    return token != null && token.isNotEmpty;
  }

  /// Get stored access token
  Future<String?> getAccessToken() async {
    return _secureStorage.read(key: _accessTokenKey);
  }

  /// Get stored refresh token
  Future<String?> getRefreshToken() async {
    return _secureStorage.read(key: _refreshTokenKey);
  }

  /// Get current Kakao user info
  Future<kakao.User> getCurrentUser() async {
    return kakao.UserApi.instance.me();
  }

  /// Logout - clear tokens and Kakao session
  Future<void> logout() async {
    try {
      await kakao.UserApi.instance.logout();
    } catch (_) {
      // Ignore Kakao logout errors
    }
    await _secureStorage.delete(key: _accessTokenKey);
    await _secureStorage.delete(key: _refreshTokenKey);
  }
}
