import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:stock_pilot_flutter/core/usecase/result.dart';
import 'package:stock_pilot_flutter/features/stock_analysis/domain/entities/stock_analysis_entities.dart';
import 'package:stock_pilot_flutter/features/stock_analysis/domain/repositories/stock_analysis_repository.dart';
import 'package:stock_pilot_flutter/features/stock_analysis/domain/usecases/stock_analysis_usecase.dart';
import 'package:stock_pilot_flutter/features/stock_analysis/presentation/controllers/stock_analyzer_controller.dart';

class _FakeStockAnalysisRepository implements StockAnalysisRepository {
  int streamCallCount = 0;

  @override
  Stream<Result<RecommendationEntity>> streamRecommendation({
    required String symbol,
    required String style,
    int intervalMs = 5000,
  }) async* {
    streamCallCount += 1;
    if (streamCallCount == 1) {
      yield Result.failure('network down');
      return;
    }

    yield Result.success(
      RecommendationEntity(
        symbol: symbol,
        marketBias: 'BULLISH',
        signal: 'BUY',
        entry: 10000,
      ),
    );
  }

  @override
  Future<Result<RecommendationEntity>> getAutoRecommendation({
    required String symbol,
    required String style,
  }) async {
    return Result.success(RecommendationEntity(symbol: symbol));
  }

  @override
  Future<Result<MarketDataEntity>> getChartData({
    required String symbol,
    required String interval,
    String range = '6mo',
    String? style,
    int limit = 280,
  }) async {
    return Result.success(
      MarketDataEntity(symbol: symbol, closePrice: 0),
    );
  }

  @override
  Future<Result<List<MarketDataEntity>>> getMarketDataList({
    int limit = 200,
  }) async {
    return Result.success(<MarketDataEntity>[]);
  }

  @override
  Future<Result<MarketDataEntity>> getMarketDataBySymbol({
    required String symbol,
    required String interval,
  }) async {
    return Result.success(MarketDataEntity(symbol: symbol, closePrice: 0));
  }

  @override
  Future<Result<List<MarketEventEntity>>> getMarketEvents({
    required String symbol,
    required String source,
    required String type,
    required String from,
    required String to,
    required int limit,
  }) async {
    return Result.success(<MarketEventEntity>[]);
  }

  @override
  Future<Result<List<MarketRecommendationEntity>>> getMarketRecommendations({
    String style = 'SWING',
    String mode = 'COMBINED',
    String source = 'TRADINGVIEW',
    int limit = 30,
  }) async {
    return Result.success(<MarketRecommendationEntity>[]);
  }

  @override
  Future<Result<List<MarketSyncStatusEntity>>> getMarketSyncStatus({
    required String source,
    required int limit,
  }) async {
    return Result.success(<MarketSyncStatusEntity>[]);
  }

  @override
  Future<Result<List<TechnicalSnapshotEntity>>> getTechnicalSnapshots({
    required String symbol,
    required String source,
    required String from,
    required String to,
    required int limit,
  }) async {
    return Result.success(<TechnicalSnapshotEntity>[]);
  }

  @override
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
  }) async {
    return Result.success(RecommendationEntity(symbol: symbol));
  }
}

void main() {
  test('controller reconnects SSE after stream failure', () async {
    final repo = _FakeStockAnalysisRepository();
    final useCase = StockAnalysisUseCase(repo);
    final controller = StockAnalyzerController(useCase);
    controller.marketSymbolController.text = 'BBCA';

    controller.startRealtimeStream();

    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(repo.streamCallCount, 1);

    await Future<void>.delayed(const Duration(seconds: 3));
    expect(repo.streamCallCount, greaterThanOrEqualTo(2));
    expect(controller.streamStatus.value, 'live');
    expect(controller.marketRecommendation.value?.signal, 'BUY');

    controller.stopRealtimeStream();
    controller.onClose();
  });
}
