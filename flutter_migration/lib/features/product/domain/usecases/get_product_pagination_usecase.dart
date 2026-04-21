import '../../../../core/network/pagination_model.dart';
import '../../../../core/usecase/result.dart';
import '../entities/product_entity.dart';
import '../repositories/product_repository.dart';

class GetProductPaginationUseCase {
  const GetProductPaginationUseCase(this._repository);

  final ProductRepository _repository;

  Future<Result<PaginationModel<ProductEntity>>> call({
    int page = 1,
    int size = 10,
    String? keyword,
  }) {
    return _repository.getProducts(page: page, size: size, keyword: keyword);
  }
}
