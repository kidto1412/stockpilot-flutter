import '../../../../core/network/pagination_model.dart';
import '../../../../core/usecase/result.dart';
import '../entities/product_entity.dart';

abstract class ProductRepository {
  Future<Result<PaginationModel<ProductEntity>>> getProducts({
    int page = 1,
    int size = 10,
    String? keyword,
  });
}
