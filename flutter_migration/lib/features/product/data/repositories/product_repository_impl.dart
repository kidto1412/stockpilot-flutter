import 'package:dio/dio.dart';

import '../../../../core/network/pagination_model.dart';
import '../../../../core/usecase/result.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_remote_datasource.dart';

class ProductRepositoryImpl implements ProductRepository {
  const ProductRepositoryImpl(this._remoteDataSource);

  final ProductRemoteDataSource _remoteDataSource;

  @override
  Future<Result<PaginationModel<ProductEntity>>> getProducts({
    int page = 1,
    int size = 10,
    String? keyword,
  }) async {
    try {
      final data = await _remoteDataSource.getProducts(
        page: page,
        size: size,
        keyword: keyword,
      );

      return Result.success(
        PaginationModel<ProductEntity>(
          content: data.content.map((item) => item.toEntity()).toList(),
          page: data.page,
          size: data.size,
          total: data.total,
          totalPages: data.totalPages,
          hasNextPage: data.hasNextPage,
          hasPrevPage: data.hasPrevPage,
        ),
      );
    } on DioException catch (e) {
      return Result.failure(_readError(e));
    } catch (_) {
      return Result.failure('Gagal mengambil data produk');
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
