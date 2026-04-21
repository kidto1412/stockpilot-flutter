import 'package:get/get.dart';

import '../../domain/entities/stock_analysis_entities.dart';
import '../../domain/usecases/stock_analysis_usecase.dart';

class MarketWatchlistController extends GetxController {
  MarketWatchlistController(this._useCase);

  final StockAnalysisUseCase _useCase;

  final style = 'SWING'.obs;
  final mode = 'COMBINED'.obs;
  final source = 'TRADINGVIEW'.obs;
  final recommendationLimit = 30.obs;
  final watchlistLimit = 200.obs;

  final loadingRecommendations = false.obs;
  final loadingWatchlist = false.obs;
  final recommendationError = ''.obs;
  final watchlistError = ''.obs;

  final recommendations = <MarketRecommendationEntity>[].obs;
  final watchlist = <MarketDataEntity>[].obs;

  final chartVisible = false.obs;
  final chartLoading = false.obs;
  final chartError = ''.obs;
  final chartSymbol = ''.obs;
  final chartInterval = '1d'.obs;
  final chartCandles = <CandleEntity>[].obs;
  final chartSupports = <double>[].obs;
  final chartResistances = <double>[].obs;
  final chartNearestSupport = RxnDouble();
  final chartNearestResistance = RxnDouble();
  final chartRecommendation = Rxn<RecommendationEntity>();

  @override
  void onInit() {
    super.onInit();
    refreshAll();
  }

  Future<void> refreshAll() async {
    await Future.wait([loadRecommendations(), loadWatchlist()]);
  }

  Future<void> loadRecommendations() async {
    loadingRecommendations.value = true;
    recommendationError.value = '';

    final result = await _useCase.getMarketRecommendations(
      style: style.value,
      mode: mode.value,
      source: source.value,
      limit: recommendationLimit.value,
    );

    loadingRecommendations.value = false;

    if (!result.isSuccess) {
      recommendationError.value =
          result.error ?? 'Gagal memuat recommendations';
      recommendations.clear();
      return;
    }

    recommendations.assignAll(result.data ?? <MarketRecommendationEntity>[]);
  }

  Future<void> loadWatchlist() async {
    loadingWatchlist.value = true;
    watchlistError.value = '';

    final result =
        await _useCase.getMarketDataList(limit: watchlistLimit.value);
    loadingWatchlist.value = false;

    if (!result.isSuccess) {
      watchlistError.value = result.error ?? 'Gagal memuat watchlist';
      watchlist.clear();
      return;
    }

    watchlist.assignAll(result.data ?? <MarketDataEntity>[]);
  }

  Future<void> openChartFromRecommendation(
      MarketRecommendationEntity item) async {
    final symbol = item.symbol.trim().toUpperCase();
    final interval = style.value == 'SCALPING'
        ? '15m'
        : style.value == 'DAILY'
            ? '1d'
            : '4h';

    chartVisible.value = true;
    chartSymbol.value = 'IDX:$symbol';
    chartInterval.value = interval;
    chartError.value = '';

    if (item.candles.isNotEmpty) {
      chartLoading.value = false;
      chartCandles.assignAll(item.candles);
      chartSupports.clear();
      chartResistances.clear();
      chartNearestSupport.value = null;
      chartNearestResistance.value = null;
      chartRecommendation.value = null;
      return;
    }

    await _loadChartFromApi(symbol, interval);
  }

  Future<void> openChartFromWatchlist(MarketDataEntity item) async {
    final symbol = item.symbol.trim().toUpperCase();
    final interval = item.interval?.isNotEmpty == true ? item.interval! : '1d';

    chartVisible.value = true;
    chartSymbol.value = 'IDX:$symbol';
    chartInterval.value = interval;
    chartError.value = '';

    if (item.candles.isNotEmpty) {
      chartLoading.value = false;
      chartCandles.assignAll(item.candles);
      chartSupports.clear();
      chartResistances.clear();
      chartNearestSupport.value = null;
      chartNearestResistance.value = null;
      chartRecommendation.value = null;
      return;
    }

    await _loadChartFromApi(symbol, interval);
  }

  Future<void> changeChartInterval(String interval) async {
    final symbol = chartSymbol.value.replaceAll('IDX:', '').trim();
    if (symbol.isEmpty) {
      return;
    }
    chartInterval.value = interval;
    await _loadChartFromApi(symbol, interval);
  }

  Future<void> _loadChartFromApi(String symbol, String interval) async {
    chartLoading.value = true;
    chartError.value = '';

    final result = await _useCase.getChartData(
      symbol: symbol,
      interval: interval,
      style: style.value.toLowerCase(),
      range: '5y',
      limit: 300,
    );

    chartLoading.value = false;

    if (!result.isSuccess || result.data == null) {
      chartError.value = result.error ?? 'Gagal mengambil chart data';
      chartCandles.clear();
      chartSupports.clear();
      chartResistances.clear();
      chartNearestSupport.value = null;
      chartNearestResistance.value = null;
      chartRecommendation.value = null;
      return;
    }

    final data = result.data!;
    chartCandles.assignAll(data.candles);
    chartSupports.assignAll(data.supports);
    chartResistances.assignAll(data.resistances);
    chartNearestSupport.value = data.nearestSupport;
    chartNearestResistance.value = data.nearestResistance;
    chartRecommendation.value = data.chartRecommendation;
    if (chartCandles.isEmpty) {
      chartError.value = 'Data candle belum tersedia';
    }
  }

  void closeChart() {
    chartVisible.value = false;
    chartError.value = '';
    chartCandles.clear();
    chartSupports.clear();
    chartResistances.clear();
    chartNearestSupport.value = null;
    chartNearestResistance.value = null;
    chartRecommendation.value = null;
  }
}
