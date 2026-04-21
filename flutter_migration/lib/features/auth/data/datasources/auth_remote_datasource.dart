import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_response_model.dart';
import '../../../../core/network/dio_client.dart';
import '../models/login_response_model.dart';
import '../models/profile_model.dart';

class AuthRemoteDataSource {
  const AuthRemoteDataSource(this._dioClient);

  final DioClient _dioClient;

  Future<LoginResponseModel> login({
    required String username,
    required String password,
  }) async {
    final response = await _dioClient.client.post<Map<String, dynamic>>(
      ApiConstants.login,
      data: {'username': username, 'password': password},
    );

    final body = ApiResponseModel<LoginResponseModel>.fromJson(
      response.data ?? <String, dynamic>{},
      (json) => LoginResponseModel.fromJson(json as Map<String, dynamic>),
    );

    return body.data;
  }

  Future<ProfileModel> getProfile({String? role}) async {
    final normalizedRole = (role ?? '').toUpperCase();
    final path = normalizedRole == 'OWNER'
        ? ApiConstants.profileOwner
        : ApiConstants.profileStaff;

    final response = await _dioClient.client.get<Map<String, dynamic>>(path);

    final body = ApiResponseModel<ProfileModel>.fromJson(
      response.data ?? <String, dynamic>{},
      (json) => ProfileModel.fromJson(json as Map<String, dynamic>),
    );

    return body.data;
  }

  Future<void> logout() async {
    await _dioClient.client.post<Map<String, dynamic>>(
      ApiConstants.logout,
      data: <String, dynamic>{},
    );
  }
}
