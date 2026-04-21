import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_response_model.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/pagination_model.dart';
import '../models/product_model.dart';

class ProductRemoteDataSource {
  const ProductRemoteDataSource(this._dioClient);

  final DioClient _dioClient;

  Future<PaginationModel<ProductModel>> getProducts({
    int page = 1,
    int size = 10,
    String? keyword,
  }) async {
    final response = await _dioClient.client.get<Map<String, dynamic>>(
      ApiConstants.productPagination,
      queryParameters: {
        'page': page,
        'size': size,
        if (keyword != null && keyword.isNotEmpty) 'keyword': keyword,
      },
    );

    final body = ApiResponseModel<PaginationModel<ProductModel>>.fromJson(
      response.data ?? <String, dynamic>{},
      (json) => PaginationModel<ProductModel>.fromJson(
        json as Map<String, dynamic>,
        ProductModel.fromJson,
      ),
    );

    return body.data;
  }
}
