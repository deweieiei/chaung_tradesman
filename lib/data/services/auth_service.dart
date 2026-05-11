import 'api_client.dart';
import 'storage_service.dart';
import '../models/user.dart';
import '../../core/constants/api.dart';

class AuthService {
  static Future<Map<String, dynamic>> login({
    required String identifier,
    required String password,
  }) async {
    final data = await ApiClient.post(Api.login, data: {
      'identifier': identifier,
      'password':   password,
    });
    await StorageService.saveTokens(
      accessToken:  data['accessToken'],
      refreshToken: data['refreshToken'],
    );
    return data;
  }

  static Future<void> register({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirm,
  }) async {
    final data = await ApiClient.post(Api.register, data: {
      'firstName':       firstName,
      'lastName':        lastName,
      'email':           email,
      'phone':           phone,
      'password':        password,
      'passwordConfirm': passwordConfirm,
      'role':            'worker',
      'acceptTerms':     true,
    });
    await StorageService.saveTokens(
      accessToken:  data['accessToken'],
      refreshToken: data['refreshToken'],
    );
  }

  static Future<void> logout() async {
    try {
      final rt = await StorageService.getRefreshToken();
      await ApiClient.post(Api.logout, data: {'refreshToken': rt});
    } catch (_) {}
    await StorageService.clearTokens();
  }

  static Future<AppUser> getMe() async {
    final data = await ApiClient.get(Api.me);
    return AppUser.fromJson(data);
  }

  static Future<void> forgotPassword({required String identifier}) async {
    await ApiClient.post(Api.forgotPass, data: {'identifier': identifier});
  }

  static Future<void> verifyOtp({
    required String identifier,
    required String code,
    required String purpose,
  }) async {
    await ApiClient.post(Api.verifyOtp, data: {
      'identifier': identifier,
      'code':       code,
      'purpose':    purpose,
    });
  }

  static Future<void> resetPassword({
    required String identifier,
    required String code,
    required String newPassword,
  }) async {
    await ApiClient.post(Api.resetPass, data: {
      'identifier':  identifier,
      'code':        code,
      'newPassword': newPassword,
    });
  }

  static Future<void> resendOtp({
    required String identifier,
    required String purpose,
  }) async {
    await ApiClient.post(Api.resendOtp, data: {
      'identifier': identifier,
      'purpose':    purpose,
    });
  }
}
