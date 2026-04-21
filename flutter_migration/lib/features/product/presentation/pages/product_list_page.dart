import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/product_controller.dart';

class ProductListPage extends GetView<ProductController> {
  const ProductListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Produk')),
      body: Obx(() {
        if (controller.isLoading.value && controller.products.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.products.isEmpty) {
          return const Center(child: Text('Belum ada produk'));
        }

        return RefreshIndicator(
          onRefresh: controller.refreshProducts,
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: controller.products.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, index) {
              final product = controller.products[index];
              return Card(
                child: ListTile(
                  title: Text(product.name),
                  subtitle: Text('SKU: ${product.sku ?? '-'}'),
                  trailing: Text('Stok: ${product.stock}'),
                ),
              );
            },
          ),
        );
      }),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: controller.loadNextPage,
        label: const Text('Muat Lagi'),
        icon: const Icon(Icons.expand_more),
      ),
    );
  }
}
