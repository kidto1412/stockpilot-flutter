import '../../../../core/usecase/result.dart';
import '../entities/stock_analysis_entities.dart';

abstract class StockAnalysisRepository {
  Future<Result<List<MarketRecommendationEntity>>> getMarketRecommendations({
    String style = 'SWING',
    String mode = 'COMBINED',
    String source = 'TRADINGVIEW',
    int limit = 30,
  });

  Future<Result<List<MarketDataEntity>>> getMarketDataList({
    int limit = 200,
  });

  Future<Result<RecommendationEntity>> getAutoRecommendation({
    required String symbol,
    required String style,
  });

  Future<Result<RecommendationEntity>> getManualRecommendation({
    required String symbol,
    required double closePrice,
    required double rsi,
    required double macdHistogram,
    required double volumeRatio,
    required String liquiditySweep,
    required double bidOfferImbalance,
    required double ema20,
    required double ema50,
    required double foreignFlowBillion,
    required double brokerNetBuyTop3Billion,
  });

  Future<Result<MarketDataEntity>> getMarketDataBySymbol({
    required String symbol,
    required String interval,
  });

  Future<Result<List<TechnicalSnapshotEntity>>> getTechnicalSnapshots({
    required String symbol,
    required String source,
    required String from,
    required String to,
    required int limit,
  });

  Future<Result<List<MarketEventEntity>>> getMarketEvents({
    required String symbol,
    required String source,
    required String type,
    required String from,
    required String to,
    required int limit,
  });

  Future<Result<List<MarketSyncStatusEntity>>> getMarketSyncStatus({
    required String source,
    required int limit,
  });

  Future<Result<MarketDataEntity>> getChartData({
    required String symbol,
    required String interval,
    String range = '6mo',
    String? style,
    int limit = 280,
  });

  Stream<Result<RecommendationEntity>> streamRecommendation({
    required String symbol,
    required String style,
    int intervalMs = 5000,
  });
}
