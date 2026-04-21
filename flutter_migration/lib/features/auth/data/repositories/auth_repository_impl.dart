import 'package:dio/dio.dart';

import '../../../../core/usecase/result.dart';
import '../../../../core/storage/token_storage.dart';
import '../../domain/entities/auth_user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._remoteDataSource, this._tokenStorage);

  final AuthRemoteDataSource _remoteDataSource;
  final TokenStorage _tokenStorage;

  @override
  Future<Result<void>> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await _remoteDataSource.login(
        username: username,
        password: password,
      );
      await _tokenStorage.saveToken(response.token);
      return Result.success(null);
    } on DioException catch (e) {
      return Result.failure(_readError(e));
    } catch (_) {
      return Result.failure('Gagal login');
    }
  }

  @override
  Future<Result<AuthUserEntity>> getProfile({String? role}) async {
    try {
      try {
        final data = await _remoteDataSource.getProfile(role: role ?? 'OWNER');
        return Result.success(data.toEntity());
      } catch (_) {
        final data = await _remoteDataSource.getProfile(role: 'STAFF');
        return Result.success(data.toEntity());
      }
    } on DioException catch (e) {
      return Result.failure(_readError(e));
    } catch (_) {
      return Result.failure('Gagal mengambil profile');
    }
  }

  @override
  Future<Result<void>> logout() async {
    try {
      await _remoteDataSource.logout();
      await _tokenStorage.clearToken();
      return Result.success(null);
    } on DioException catch (e) {
      return Result.failure(_readError(e));
    } catch (_) {
      return Result.failure('Gagal logout');
    }
  }

  String _readError(DioException error) {
    if (error.response?.data is Map<String, dynamic>) {
      return (error.response?.data['message'] as String?) ??
          'Terjadi kesalahan';
    }
    return error.message ?? 'Terjadi kesalahan';
  }
}
