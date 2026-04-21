import 'package:get/get.dart';

import '../../../../core/network/dio_client.dart';
import '../../data/datasources/product_remote_datasource.dart';
import '../../data/repositories/product_repository_impl.dart';
import '../../domain/repositories/product_repository.dart';
import '../../domain/usecases/get_product_pagination_usecase.dart';
import '../controllers/product_controller.dart';

class ProductBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProductRemoteDataSource>(
      () => ProductRemoteDataSource(Get.find<DioClient>()),
      fenix: true,
    );
    Get.lazyPut<ProductRepository>(
      () => ProductRepositoryImpl(Get.find()),
      fenix: true,
    );
    Get.lazyPut<GetProductPaginationUseCase>(
      () => GetProductPaginationUseCase(Get.find()),
      fenix: true,
    );
    Get.lazyPut<ProductController>(
      () => ProductController(Get.find()),
      fenix: true,
    );
  }
}
