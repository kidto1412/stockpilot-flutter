import 'package:sse_client/sse_client.dart';
import '../../../../core/network/dio_client.dart';

class StockAnalysisRemoteDataSource {
  const StockAnalysisRemoteDataSource(this._dioClient);

  static const _prefix = '/stockpilot';
  final DioClient _dioClient;

  Future<dynamic> getMarketRecommendations({
    required String style,
    required String mode,
    required String source,
    required int limit,
  }) async {
    final response = await _dioClient.client.get<dynamic>(
      '$_prefix/market/recommendations',
      queryParameters: {
        'style': style,
        'mode': mode,
        'source': source,
        'limit': limit,
      },
    );

    return response.data;
  }

  Future<dynamic> getMarketDataList({required int limit}) async {
    final response = await _dioClient.client.get<dynamic>(
      '$_prefix/stock-analysis/market-data',
      queryParameters: {'limit': limit},
    );
    return response.data;
  }

  Future<dynamic> getAutoRecommendation({
    required String symbol,
    // required String style,
  }) async {
    final response = await _dioClient.client.post<dynamic>(
      '$_prefix/stock-analysis/recommendation/auto',
      data: {
        'symbol': symbol,
        'liquiditySweep': 'BULLISH',
        'bidOfferImbalance': 0.25,
        'foreignFlowBillion': 15.5,
        'brokerNetBuyTop3Billion': 8.3,
        'tradingViewIndicators': ['RSI', 'MACD', 'VWAP', 'EMA'],
        // 'style': style,
      },
    );

    return response.data;
  }

  Future<dynamic> getManualRecommendation({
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
    final response = await _dioClient.client.post<dynamic>(
      '$_prefix/stock-analysis/recommendation',
      data: {
        'symbol': symbol,
        'closePrice': closePrice,
        'rsi': rsi,
        'macdHistogram': macdHistogram,
        'volumeRatio': volumeRatio,
        'liquiditySweep': liquiditySweep,
        'bidOfferImbalance': bidOfferImbalance,
        'ema20': ema20,
        'ema50': ema50,
        'foreignFlowBillion': foreignFlowBillion,
        'brokerNetBuyTop3Billion': brokerNetBuyTop3Billion,
        'tradingViewIndicators': ['RSI', 'MACD', 'VWAP'],
      },
    );

    return response.data;
  }

  Future<dynamic> getMarketDataBySymbol({
    required String symbol,
    required String interval,
  }) async {
    final response = await _dioClient.client.get<dynamic>(
      '$_prefix/stock-analysis/market-data/$symbol',
      queryParameters: {'interval': interval, 'range': '6mo', 'limit': 300},
    );

    return response.data;
  }

  Future<dynamic> getTechnicalSnapshots({
    required String symbol,
    required String source,
    required String from,
    required String to,
    required int limit,
  }) async {
    final response = await _dioClient.client.get<dynamic>(
      '$_prefix/market/technical',
      queryParameters: {
        if (symbol.isNotEmpty) 'symbol': symbol,
        if (source.isNotEmpty) 'source': source,
        if (from.isNotEmpty) 'from': from,
        if (to.isNotEmpty) 'to': to,
        'limit': limit,
      },
    );

    return response.data;
  }

  Future<dynamic> getMarketEvents({
    required String symbol,
    required String source,
    required String type,
    required String from,
    required String to,
    required int limit,
  }) async {
    final response = await _dioClient.client.get<dynamic>(
      '$_prefix/market/events',
      queryParameters: {
        if (symbol.isNotEmpty) 'symbol': symbol,
        if (source.isNotEmpty) 'source': source,
        if (type.isNotEmpty) 'type': type,
        if (from.isNotEmpty) 'from': from,
        if (to.isNotEmpty) 'to': to,
        'limit': limit,
      },
    );

    return response.data;
  }

  Future<dynamic> getMarketSyncStatus({
    required String source,
    required int limit,
  }) async {
    final response = await _dioClient.client.get<dynamic>(
      '$_prefix/market/sync-status',
      queryParameters: {
        if (source.isNotEmpty) 'source': source,
        'limit': limit,
      },
    );

    return response.data;
  }

  Future<dynamic> getChartData({
    required String symbol,
    required String interval,
    String range = '6mo',
    String? style,
    int limit = 280,
  }) async {
    final response = await _dioClient.client.get<dynamic>(
      '$_prefix/stock-analysis/chart/$symbol',
      queryParameters: {
        'interval': interval,
        'range': range,
        if (style != null) 'style': style,
        'limit': limit,
      },
    );
    return response.data;
  }

  /// SSE/streaming rekomendasi otomatis
  Stream<dynamic> streamRecommendation({
    required String symbol,
    required String style,
    int intervalMs = 5000,
  }) {
    final baseUrl = _dioClient.client.options.baseUrl;
    final path = '$_prefix/stock-analysis/stream/$symbol';
    final uri =
        Uri.parse(baseUrl + path + '?style=$style&intervalMs=$intervalMs');

    final sse = SseClient.connect(uri);
    return sse.stream!;
    // return Stream.empty(); // Placeholder until SSE implementation is added
  }
}
