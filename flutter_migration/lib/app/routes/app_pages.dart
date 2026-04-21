import 'package:get/get.dart';

import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/product/presentation/pages/product_list_page.dart';
import '../../features/stock_analysis/presentation/pages/stock_analysis_app_page.dart';
import 'app_routes.dart';

class AppPages {
  const AppPages._();

  static final pages = <GetPage<dynamic>>[
    GetPage<dynamic>(
      name: AppRoutes.stockAnalysis,
      page: () => const StockAnalysisAppPage(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.login,
      page: () => const LoginPage(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.productList,
      page: () => const ProductListPage(),
    ),
  ];
}
