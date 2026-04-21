import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../core/network/dio_client.dart';
import '../../core/storage/token_storage.dart';
import '../../features/auth/presentation/bindings/auth_binding.dart';
import '../../features/product/presentation/bindings/product_binding.dart';
import '../../features/stock_analysis/presentation/bindings/stock_analysis_binding.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<GetStorage>(() => GetStorage(), fenix: true);
    Get.lazyPut<TokenStorage>(() => TokenStorage(Get.find()), fenix: true);
    Get.lazyPut<DioClient>(() => DioClient(Get.find()), fenix: true);

    AuthBinding().dependencies();
    ProductBinding().dependencies();
    StockAnalysisBinding().dependencies();
  }
}
