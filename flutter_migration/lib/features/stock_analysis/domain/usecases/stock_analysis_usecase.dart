import '../../../../core/usecase/result.dart';
import '../entities/stock_analysis_entities.dart';
import '../repositories/stock_analysis_repository.dart';

class StockAnalysisUseCase {
  const StockAnalysisUseCase(this._repository);

  final StockAnalysisRepository _repository;

  Future<Result<List<MarketRecommendationEntity>>> getMarketRecommendations({
    String style = 'SWING',
    String mode = 'COMBINED',
    String source = 'TRADINGVIEW',
    int limit = 30,
  }) {
    return _repository.getMarketRecommendations(
      style: style,
      mode: mode,
      source: source,
      limit: limit,
    );
  }

  Future<Result<List<MarketDataEntity>>> getMarketDataList({
    int limit = 200,
  }) {
    return _repository.getMarketDataList(limit: limit);
  }

  Future<Result<RecommendationEntity>> getAutoRecommendation({
    required String symbol,
    required String style,
  }) {
    return _repository.getAutoRecommendation(symbol: symbol, style: style);
  }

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
  }) {
    return _repository.getManualRecommendation(
      symbol: symbol,
      closePrice: closePrice,
      rsi: rsi,
      macdHistogram: macdHistogram,
      volumeRatio: volumeRatio,
      liquiditySweep: liquiditySweep,
      bidOfferImbalance: bidOfferImbalance,
      ema20: ema20,
      ema50: ema50,
      foreignFlowBillion: foreignFlowBillion,
      brokerNetBuyTop3Billion: brokerNetBuyTop3Billion,
    );
  }

  Future<Result<MarketDataEntity>> getMarketDataBySymbol({
    required String symbol,
    required String interval,
  }) {
    return _repository.getMarketDataBySymbol(
        symbol: symbol, interval: interval);
  }

  Future<Result<List<TechnicalSnapshotEntity>>> getTechnicalSnapshots({
    required String symbol,
    required String source,
    required String from,
    required String to,
    required int limit,
  }) {
    return _repository.getTechnicalSnapshots(
      symbol: symbol,
      source: source,
      from: from,
      to: to,
      limit: limit,
    );
  }

  Future<Result<List<MarketEventEntity>>> getMarketEvents({
    required String symbol,
    required String source,
    required String type,
    required String from,
    required String to,
    required int limit,
  }) {
    return _repository.getMarketEvents(
      symbol: symbol,
      source: source,
      type: type,
      from: from,
      to: to,
      limit: limit,
    );
  }

  Future<Result<List<MarketSyncStatusEntity>>> getMarketSyncStatus({
    required String source,
    required int limit,
  }) {
    return _repository.getMarketSyncStatus(source: source, limit: limit);
  }

  Future<Result<MarketDataEntity>> getChartData({
    required String symbol,
    required String interval,
    String range = '6mo',
    String? style,
    int limit = 280,
  }) {
    return _repository.getChartData(
      symbol: symbol,
      interval: interval,
      range: range,
      style: style,
      limit: limit,
    );
  }

  Stream<Result<RecommendationEntity>> streamRecommendation({
    required String symbol,
    required String style,
    int intervalMs = 5000,
  }) {
    return _repository.streamRecommendation(
      symbol: symbol,
      style: style,
      intervalMs: intervalMs,
    );
  }
}
