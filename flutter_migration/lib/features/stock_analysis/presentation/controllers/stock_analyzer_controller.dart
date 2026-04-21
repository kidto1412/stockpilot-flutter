import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:async';

import '../../../../core/usecase/result.dart';
import '../../domain/entities/stock_analysis_entities.dart';
import '../../domain/usecases/stock_analysis_usecase.dart';

class StockAnalyzerController extends GetxController {
  StockAnalyzerController(this._useCase);

  final StockAnalysisUseCase _useCase;

  final viewMode = 'quick'.obs;
  final selectedStyle = 'daily'.obs;

  final quickSymbolController = TextEditingController(text: 'BBCA');
  final marketSymbolController = TextEditingController(text: 'BBCA');
  final manualSymbolController = TextEditingController(text: 'BBCA');
  final manualPriceController = TextEditingController(text: '10125');
  final manualRsiController = TextEditingController(text: '60');
  final manualMacdController = TextEditingController(text: '150');
  final manualVolumeController = TextEditingController(text: '1.3');
  final manualLiquidity = 'BULLISH'.obs;
  final manualBidOfferController = TextEditingController(text: '0.25');
  final manualEma20Controller = TextEditingController(text: '10000');
  final manualEma50Controller = TextEditingController(text: '9900');
  final manualForeignFlowController = TextEditingController(text: '15');
  final manualBrokerFlowController = TextEditingController(text: '8');

  final intelSymbolController = TextEditingController(text: 'BBCA');
  final intelSourceController = TextEditingController();
  final intelFromController = TextEditingController();
  final intelToController = TextEditingController();
  final intelLimitController = TextEditingController(text: '20');
  final intelEventType = 'OFFICIAL_NEWS'.obs;

  final quickLoading = false.obs;
  final manualLoading = false.obs;
  final marketLoading = false.obs;
  final intelLoading = false.obs;

  final quickError = ''.obs;
  final manualError = ''.obs;
  final marketError = ''.obs;
  final intelError = ''.obs;

  final quickRecommendation = Rxn<RecommendationEntity>();
  final manualRecommendation = Rxn<RecommendationEntity>();
  final marketRecommendation = Rxn<RecommendationEntity>();
  final marketData = Rxn<MarketDataEntity>();

  final streamStatus = 'idle'.obs;
  final streamError = ''.obs;
  final streamMessage = ''.obs;
  final streamLastUpdateAt = ''.obs;
  StreamSubscription<Result<RecommendationEntity>>? _streamSubscription;
  Timer? _streamReconnectTimer;
  bool _streamManuallyStopped = true;
  int _reconnectAttempt = 0;

  int get reconnectAttempt => _reconnectAttempt;

  final chartVisible = false.obs;
  final chartLoading = false.obs;
  final chartError = ''.obs;
  final chartSymbol = ''.obs;
  final chartInterval = '60m'.obs;
  final chartCandles = <CandleEntity>[].obs;
  final chartSupports = <double>[].obs;
  final chartResistances = <double>[].obs;
  final chartNearestSupport = RxnDouble();
  final chartNearestResistance = RxnDouble();
  final chartRecommendation = Rxn<RecommendationEntity>();

  final technicalSnapshots = <TechnicalSnapshotEntity>[].obs;
  final marketEvents = <MarketEventEntity>[].obs;
  final syncStatuses = <MarketSyncStatusEntity>[].obs;

  String get apiStyle {
    switch (selectedStyle.value) {
      case 'swing':
        return 'SWING';
      case 'scalping':
        return 'SCALPING';
      default:
        return 'DAILY';
    }
  }

  Future<void> quickScan() async {
    final symbol = quickSymbolController.text.trim().toUpperCase();
    if (symbol.isEmpty) {
      quickError.value = 'Symbol tidak boleh kosong';
      return;
    }

    quickLoading.value = true;
    quickError.value = '';
    final result = await _useCase.getAutoRecommendation(
      symbol: symbol,
      style: apiStyle,
    );
    quickLoading.value = false;

    if (!result.isSuccess || result.data == null) {
      quickError.value = result.error ?? 'Gagal ambil quick recommendation';
      return;
    }

    quickRecommendation.value = result.data;
  }

  Future<void> generateManualRecommendation() async {
    final symbol = manualSymbolController.text.trim().toUpperCase();
    if (symbol.isEmpty) {
      manualError.value = 'Symbol tidak boleh kosong';
      return;
    }

    manualLoading.value = true;
    manualError.value = '';

    final result = await _useCase.getManualRecommendation(
      symbol: symbol,
      closePrice: _toDouble(manualPriceController.text, 0),
      rsi: _toDouble(manualRsiController.text, 50),
      macdHistogram: _toDouble(manualMacdController.text, 0),
      volumeRatio: _toDouble(manualVolumeController.text, 1),
      liquiditySweep: manualLiquidity.value,
      bidOfferImbalance: _toDouble(manualBidOfferController.text, 0),
      ema20: _toDouble(manualEma20Controller.text, 0),
      ema50: _toDouble(manualEma50Controller.text, 0),
      foreignFlowBillion: _toDouble(manualForeignFlowController.text, 0),
      brokerNetBuyTop3Billion: _toDouble(manualBrokerFlowController.text, 0),
    );

    manualLoading.value = false;

    if (!result.isSuccess || result.data == null) {
      manualError.value = result.error ?? 'Gagal generate recommendation';
      return;
    }

    manualRecommendation.value = result.data;
  }

  Future<void> fetchMarketData() async {
    final symbol = marketSymbolController.text.trim().toUpperCase();
    if (symbol.isEmpty) {
      marketError.value = 'Symbol tidak boleh kosong';
      return;
    }

    marketLoading.value = true;
    marketError.value = '';

    final marketResult = await _useCase.getMarketDataBySymbol(
      symbol: symbol,
      interval: '60m',
    );

    final recommendationResult = await _useCase.getAutoRecommendation(
      symbol: symbol,
      style: apiStyle,
    );

    marketLoading.value = false;

    if (!marketResult.isSuccess || marketResult.data == null) {
      marketError.value = marketResult.error ?? 'Gagal memuat market data';
      marketData.value = null;
      return;
    }

    marketData.value = marketResult.data;
    if (recommendationResult.isSuccess) {
      marketRecommendation.value = recommendationResult.data;
    }
  }

  Future<void> openChartForSymbol(
    String symbol, {
    String interval = '60m',
  }) async {
    final normalized = symbol.trim().toUpperCase();
    if (normalized.isEmpty) {
      return;
    }

    chartVisible.value = true;
    chartLoading.value = true;
    chartError.value = '';
    chartSymbol.value = 'IDX:$normalized';
    chartInterval.value = interval;

    final result = await _useCase.getChartData(
      symbol: normalized,
      interval: interval,
      style: apiStyle.toLowerCase(),
      range: '6mo',
      limit: 280,
    );

    chartLoading.value = false;

    if (!result.isSuccess || result.data == null) {
      chartError.value = result.error ?? 'Gagal memuat chart';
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

  Future<void> changeChartInterval(String interval) async {
    final normalized = chartSymbol.value.replaceAll('IDX:', '').trim();
    if (normalized.isEmpty) {
      return;
    }
    await openChartForSymbol(normalized, interval: interval);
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

  void startRealtimeStream() {
    final symbol = marketSymbolController.text.trim().toUpperCase();
    if (symbol.isEmpty) {
      streamStatus.value = 'error';
      streamError.value = 'Symbol realtime stream tidak boleh kosong.';
      return;
    }

    _streamManuallyStopped = false;
    _cancelRealtimeResources();
    streamStatus.value = 'connecting';
    streamError.value = '';
    streamMessage.value = 'Menyambungkan stream realtime...';

    _streamSubscription = _useCase
        .streamRecommendation(
      symbol: symbol,
      style: apiStyle.toLowerCase(),
      intervalMs: 5000,
    )
        .listen(
      (result) {
        if (!result.isSuccess || result.data == null) {
          streamStatus.value = 'error';
          streamError.value = result.error ?? 'Stream error';
          streamMessage.value = '';
          return;
        }

        marketRecommendation.value = result.data;
        streamStatus.value = 'live';
        streamError.value = '';
        streamLastUpdateAt.value = DateTime.now().toIso8601String();
        streamMessage.value = 'Update realtime diterima untuk $symbol';
        _reconnectAttempt = 0;
      },
      onError: (error) {
        streamStatus.value = 'error';
        streamError.value = error.toString();
        streamMessage.value = '';
        _scheduleReconnect(symbol);
      },
      onDone: () {
        if (streamStatus.value != 'error' && !_streamManuallyStopped) {
          _scheduleReconnect(symbol);
        } else if (streamStatus.value != 'error') {
          streamStatus.value = 'idle';
          streamMessage.value = '';
        }
      },
      cancelOnError: false,
    );
  }

  void stopRealtimeStream() {
    _streamManuallyStopped = true;
    _cancelRealtimeResources();
    streamStatus.value = 'idle';
    streamMessage.value = '';
    streamError.value = '';
  }

  void _scheduleReconnect(String symbol) {
    if (_streamManuallyStopped) {
      return;
    }

    _streamReconnectTimer?.cancel();
    _reconnectAttempt += 1;
    final seconds = _reconnectAttempt <= 1
        ? 2
        : _reconnectAttempt <= 2
            ? 5
            : _reconnectAttempt <= 3
                ? 10
                : 20;

    streamStatus.value = 'connecting';
    streamMessage.value =
        'Stream terputus, reconnect dalam ${seconds}s (attempt $_reconnectAttempt)';

    _streamReconnectTimer = Timer(Duration(seconds: seconds), () {
      if (_streamManuallyStopped) {
        return;
      }
      marketSymbolController.text = symbol;
      startRealtimeStream();
    });
  }

  void _cancelRealtimeResources() {
    _streamReconnectTimer?.cancel();
    _streamReconnectTimer = null;
    _streamSubscription?.cancel();
    _streamSubscription = null;
  }

  Future<void> loadMarketIntelligence() async {
    final symbol = intelSymbolController.text.trim().toUpperCase();
    final source = intelSourceController.text.trim();
    final from = intelFromController.text.trim();
    final to = intelToController.text.trim();
    final limit = _toInt(intelLimitController.text, 20).clamp(1, 100);

    intelLoading.value = true;
    intelError.value = '';

    final technical = await _useCase.getTechnicalSnapshots(
      symbol: symbol,
      source: source,
      from: from,
      to: to,
      limit: limit,
    );

    final events = await _useCase.getMarketEvents(
      symbol: symbol,
      source: source,
      type: intelEventType.value,
      from: from,
      to: to,
      limit: limit,
    );

    final syncStatus = await _useCase.getMarketSyncStatus(
      source: source,
      limit: limit,
    );

    intelLoading.value = false;

    if (!technical.isSuccess || !events.isSuccess || !syncStatus.isSuccess) {
      intelError.value = technical.error ??
          events.error ??
          syncStatus.error ??
          'Gagal memuat market intelligence';
      return;
    }

    technicalSnapshots.assignAll(technical.data ?? <TechnicalSnapshotEntity>[]);
    marketEvents.assignAll(events.data ?? <MarketEventEntity>[]);
    syncStatuses.assignAll(syncStatus.data ?? <MarketSyncStatusEntity>[]);
  }

  double _toDouble(String value, double fallback) {
    return double.tryParse(value) ?? fallback;
  }

  int _toInt(String value, int fallback) {
    return int.tryParse(value) ?? fallback;
  }

  @override
  void onClose() {
    _cancelRealtimeResources();
    quickSymbolController.dispose();
    marketSymbolController.dispose();
    manualSymbolController.dispose();
    manualPriceController.dispose();
    manualRsiController.dispose();
    manualMacdController.dispose();
    manualVolumeController.dispose();
    manualBidOfferController.dispose();
    manualEma20Controller.dispose();
    manualEma50Controller.dispose();
    manualForeignFlowController.dispose();
    manualBrokerFlowController.dispose();
    intelSymbolController.dispose();
    intelSourceController.dispose();
    intelFromController.dispose();
    intelToController.dispose();
    intelLimitController.dispose();
    super.onClose();
  }
}
