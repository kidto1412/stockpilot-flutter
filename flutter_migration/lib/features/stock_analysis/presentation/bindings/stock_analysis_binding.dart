import 'package:get/get.dart';

import '../../../../core/network/dio_client.dart';
import '../../data/datasources/stock_analysis_remote_datasource.dart';
import '../../data/repositories/stock_analysis_repository_impl.dart';
import '../../domain/repositories/stock_analysis_repository.dart';
import '../../domain/usecases/stock_analysis_usecase.dart';
import '../controllers/market_watchlist_controller.dart';
import '../controllers/stock_analysis_app_controller.dart';
import '../controllers/stock_analyzer_controller.dart';

class StockAnalysisBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<StockAnalysisRemoteDataSource>(
      () => StockAnalysisRemoteDataSource(Get.find<DioClient>()),
      fenix: true,
    );
    Get.lazyPut<StockAnalysisRepository>(
      () => StockAnalysisRepositoryImpl(Get.find()),
      fenix: true,
    );
    Get.lazyPut<StockAnalysisUseCase>(
      () => StockAnalysisUseCase(Get.find()),
      fenix: true,
    );

    Get.lazyPut<StockAnalysisAppController>(
      () => StockAnalysisAppController(),
      fenix: true,
    );
    Get.lazyPut<StockAnalyzerController>(
      () => StockAnalyzerController(Get.find()),
      fenix: true,
    );
    Get.lazyPut<MarketWatchlistController>(
      () => MarketWatchlistController(Get.find()),
      fenix: true,
    );
  }
}
