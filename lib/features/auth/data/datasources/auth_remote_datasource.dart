import '../../../../core/network/dio_client.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../shared/models/user_model.dart';

/// Auth response model
class AuthResponseModel {
  final String token;
  final UserModel user;

  AuthResponseModel({required this.token, required this.user});

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    return AuthResponseModel(
      token: json['token'] as String,
      user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
    );
  }
}

/// Auth data source for API calls
class AuthRemoteDataSource {
  final DioClient _dioClient;

  AuthRemoteDataSource(this._dioClient);

  /// Register new user
  Future<AuthResponseModel> register({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.register,
        data: {'email': email, 'password': password, 'name': name},
      );

      final data = response.data;
      if (data['success'] == true && data['data'] != null) {
        return AuthResponseModel.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw ServerException(message: data['message'] ?? 'Registration failed');
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: 'Registration failed: $e');
    }
  }

  /// Login user
  Future<AuthResponseModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.login,
        data: {'email': email, 'password': password},
      );

      final data = response.data;
      if (data['success'] == true && data['data'] != null) {
        return AuthResponseModel.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw ServerException(message: data['message'] ?? 'Login failed');
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: 'Login failed: $e');
    }
  }

  /// Get current user profile
  Future<UserModel> getProfile() async {
    try {
      final response = await _dioClient.get(ApiEndpoints.me);

      final data = response.data;
      if (data['success'] == true && data['data'] != null) {
        return UserModel.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw ServerException(
        message: data['message'] ?? 'Failed to get profile',
      );
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: 'Failed to get profile: $e');
    }
  }

  /// Update user profile
  Future<UserModel> updateProfile({String? name, String? avatarUrl}) async {
    try {
      final response = await _dioClient.put(
        ApiEndpoints.profile,
        data: {
          if (name != null) 'name': name,
          if (avatarUrl != null) 'avatar_url': avatarUrl,
        },
      );

      final data = response.data;
      if (data['success'] == true && data['data'] != null) {
        return UserModel.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw ServerException(
        message: data['message'] ?? 'Failed to update profile',
      );
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: 'Failed to update profile: $e');
    }
  }

  /// Logout - clear token
  Future<void> logout() async {
    await _dioClient.clearToken();
  }

  /// Save token to storage
  Future<void> saveToken(String token) async {
    await _dioClient.saveToken(token);
  }

  /// Check if has token
  Future<bool> hasToken() async {
    return await _dioClient.hasToken();
  }
}
