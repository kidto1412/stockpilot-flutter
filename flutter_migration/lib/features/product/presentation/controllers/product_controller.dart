import 'package:get/get.dart';

import '../../domain/entities/product_entity.dart';
import '../../domain/usecases/get_product_pagination_usecase.dart';

class ProductController extends GetxController {
  ProductController(this._getProductPaginationUseCase);

  final GetProductPaginationUseCase _getProductPaginationUseCase;

  final isLoading = false.obs;
  final products = <ProductEntity>[].obs;
  final page = 1.obs;
  final hasNextPage = true.obs;

  @override
  void onInit() {
    super.onInit();
    refreshProducts();
  }

  Future<void> refreshProducts() async {
    page.value = 1;
    hasNextPage.value = true;
    products.clear();
    await _fetchProducts();
  }

  Future<void> loadNextPage() async {
    if (!hasNextPage.value || isLoading.value) {
      return;
    }
    page.value += 1;
    await _fetchProducts();
  }

  Future<void> _fetchProducts() async {
    isLoading.value = true;

    final result =
        await _getProductPaginationUseCase(page: page.value, size: 10);
    isLoading.value = false;

    if (!result.isSuccess || result.data == null) {
      Get.snackbar('Gagal', result.error ?? 'Tidak bisa memuat produk');
      if (page.value > 1) {
        page.value -= 1;
      }
      return;
    }

    final pagination = result.data!;
    hasNextPage.value = pagination.hasNextPage;

    if (page.value == 1) {
      products.assignAll(pagination.content);
    } else {
      products.addAll(pagination.content);
    }
  }
}
