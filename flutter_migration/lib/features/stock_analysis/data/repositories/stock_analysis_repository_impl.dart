import 'package:dio/dio.dart';

import '../../../../core/usecase/result.dart';
import '../../domain/entities/stock_analysis_entities.dart';
import '../../domain/repositories/stock_analysis_repository.dart';
import '../datasources/stock_analysis_remote_datasource.dart';

class StockAnalysisRepositoryImpl implements StockAnalysisRepository {
  const StockAnalysisRepositoryImpl(this._remoteDataSource);

  final StockAnalysisRemoteDataSource _remoteDataSource;

  @override
  Future<Result<List<MarketRecommendationEntity>>> getMarketRecommendations({
    String style = 'SWING',
    String mode = 'COMBINED',
    String source = 'TRADINGVIEW',
    int limit = 30,
  }) async {
    try {
      final payload = await _remoteDataSource.getMarketRecommendations(
        style: style,
        mode: mode,
        source: source,
        limit: limit,
      );
      final rows = _extractList(payload);
      final data = rows.map(_toMarketRecommendation).toList();
      return Result.success(data);
    } on DioException catch (e) {
      return Result.failure(_readError(e));
    } catch (_) {
      return Result.failure('Gagal memuat market recommendations');
    }
  }

  @override
  Future<Result<List<MarketDataEntity>>> getMarketDataList({
    int limit = 200,
  }) async {
    try {
      final payload = await _remoteDataSource.getMarketDataList(limit: limit);
      final rows = _extractList(payload);
      final data = rows.map(_toMarketData).toList();
      return Result.success(data);
    } on DioException catch (e) {
      return Result.failure(_readError(e));
    } catch (_) {
      return Result.failure('Gagal memuat watchlist market data');
    }
  }

  @override
  Future<Result<RecommendationEntity>> getAutoRecommendation({
    required String symbol,
    required String style,
  }) async {
    try {
      final payload = await _remoteDataSource.getAutoRecommendation(
        symbol: symbol,
        // style: style,
      );
      final unwrapped = _unwrap(payload);
      final recommendation = _toMap(unwrapped['recommendation']) ?? unwrapped;
      return Result.success(_toRecommendation(symbol, recommendation));
    } on DioException catch (e) {
      return Result.failure(_readError(e));
    } catch (_) {
      return Result.failure('Gagal memuat quick recommendation');
    }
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
    try {
      final payload = await _remoteDataSource.getManualRecommendation(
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
      final unwrapped = _unwrap(payload);
      return Result.success(_toRecommendation(symbol, unwrapped));
    } on DioException catch (e) {
      return Result.failure(_readError(e));
    } catch (_) {
      return Result.failure('Gagal memuat manual recommendation');
    }
  }

  @override
  Future<Result<MarketDataEntity>> getMarketDataBySymbol({
    required String symbol,
    required String interval,
  }) async {
    try {
      final payload = await _remoteDataSource.getMarketDataBySymbol(
        symbol: symbol,
        interval: interval,
      );
      final unwrapped = _unwrap(payload);
      return Result.success(_toMarketData(unwrapped));
    } on DioException catch (e) {
      return Result.failure(_readError(e));
    } catch (_) {
      return Result.failure('Gagal memuat market data');
    }
  }

  @override
  Future<Result<List<TechnicalSnapshotEntity>>> getTechnicalSnapshots({
    required String symbol,
    required String source,
    required String from,
    required String to,
    required int limit,
  }) async {
    try {
      final payload = await _remoteDataSource.getTechnicalSnapshots(
        symbol: symbol,
        source: source,
        from: from,
        to: to,
        limit: limit,
      );
      final rows = _extractList(payload);
      final data = rows.map((row) {
        final indicators = _toMap(row['indicators']);
        return TechnicalSnapshotEntity(
          symbol: _toString(row['symbol']),
          source: _toString(row['source']),
          snapshotAt: _toString(row['snapshotAt']),
          rsi: _toDouble(indicators?['rsi']),
          macd: _toDouble(indicators?['macd']),
        );
      }).toList();
      return Result.success(data);
    } on DioException catch (e) {
      return Result.failure(_readError(e));
    } catch (_) {
      return Result.failure('Gagal memuat technical snapshots');
    }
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
    try {
      final payload = await _remoteDataSource.getMarketEvents(
        symbol: symbol,
        source: source,
        type: type,
        from: from,
        to: to,
        limit: limit,
      );
      final rows = _extractList(payload);
      final data = rows.map((row) {
        return MarketEventEntity(
          title: _toString(row['title']),
          symbol: _toString(row['symbol']),
          type: _toString(row['type']),
          source: _toString(row['source']),
          eventDate: _toString(row['eventDate']),
        );
      }).toList();
      return Result.success(data);
    } on DioException catch (e) {
      return Result.failure(_readError(e));
    } catch (_) {
      return Result.failure('Gagal memuat market events');
    }
  }

  @override
  Future<Result<List<MarketSyncStatusEntity>>> getMarketSyncStatus({
    required String source,
    required int limit,
  }) async {
    try {
      final payload = await _remoteDataSource.getMarketSyncStatus(
        source: source,
        limit: limit,
      );
      final rows = _extractList(payload);
      final data = rows.map((row) {
        return MarketSyncStatusEntity(
          source: _toString(row['source']),
          status: _toString(row['status']),
          startedAt: _toString(row['startedAt']),
          finishedAt: _nullableString(row['finishedAt']),
          message: _nullableString(row['message']),
        );
      }).toList();
      return Result.success(data);
    } on DioException catch (e) {
      return Result.failure(_readError(e));
    } catch (_) {
      return Result.failure('Gagal memuat market sync status');
    }
  }

  @override
  Future<Result<MarketDataEntity>> getChartData({
    required String symbol,
    required String interval,
    String range = '6mo',
    String? style,
    int limit = 280,
  }) async {
    try {
      final payload = await _remoteDataSource.getChartData(
        symbol: symbol,
        interval: interval,
        range: range,
        style: style,
        limit: limit,
      );
      final unwrapped = _unwrap(payload);
      return Result.success(_toMarketData(unwrapped));
    } on DioException catch (e) {
      return Result.failure(_readError(e));
    } catch (_) {
      return Result.failure('Gagal memuat chart data');
    }
  }

  @override
  Stream<Result<RecommendationEntity>> streamRecommendation({
    required String symbol,
    required String style,
    int intervalMs = 5000,
  }) async* {
    try {
      await for (final event in _remoteDataSource.streamRecommendation(
        symbol: symbol,
        style: style,
        intervalMs: intervalMs,
      )) {
        final map = _toMap(event) ?? <String, dynamic>{};
        final recommendationMap = _extractRecommendationMap(map);
        if (recommendationMap == null) {
          continue;
        }

        yield Result.success(_toRecommendation(symbol, recommendationMap));
      }
    } on DioException catch (e) {
      yield Result.failure(_readError(e));
    } catch (_) {
      yield Result.failure('Realtime stream terputus');
    }
  }

  List<Map<String, dynamic>> _extractList(dynamic payload) {
    final unwrapped = _unwrap(payload);
    if (unwrapped is List) {
      return unwrapped.whereType<Map<String, dynamic>>().toList();
    }

    final data = unwrapped['data'];
    if (data is List) {
      return data.whereType<Map<String, dynamic>>().toList();
    }
    if (data is Map<String, dynamic>) {
      final items = data['items'];
      if (items is List) {
        return items.whereType<Map<String, dynamic>>().toList();
      }
      final content = data['content'];
      if (content is List) {
        return content.whereType<Map<String, dynamic>>().toList();
      }
    }

    final items = unwrapped['items'];
    if (items is List) {
      return items.whereType<Map<String, dynamic>>().toList();
    }
    final content = unwrapped['content'];
    if (content is List) {
      return content.whereType<Map<String, dynamic>>().toList();
    }

    return <Map<String, dynamic>>[];
  }

  MarketRecommendationEntity _toMarketRecommendation(Map<String, dynamic> row) {
    final reasons = row['reasons'] is List
        ? (row['reasons'] as List).map((e) => e.toString()).toList()
        : <String>[];

    final candlesRaw =
        row['candles'] is List ? row['candles'] as List : <dynamic>[];
    final candles =
        candlesRaw.whereType<Map<String, dynamic>>().map(_toCandle).toList();

    return MarketRecommendationEntity(
      symbol: _toString(row['symbol']),
      action: _nullableString(row['action']),
      score: _nullableDouble(row['score']),
      confidence: _nullableString(row['confidence']),
      reasons: reasons,
      candles: candles,
    );
  }

  MarketDataEntity _toMarketData(Map<String, dynamic> row) {
    final indicators = _toMap(row['indicators']) ?? <String, dynamic>{};
    final source = _toMap(row['source']) ?? <String, dynamic>{};
    final supportResistance = _toMap(row['supportResistance']) ??
        _toMap(row['support_resistance']) ??
        _toMap(row['levels']) ??
        <String, dynamic>{};

    final recommendationMap = _toMap(row['recommendation']) ??
        _toMap(row['recommendations']) ??
        _toMap(row['reco']) ??
        <String, dynamic>{};

    final recommendation = recommendationMap.isEmpty
        ? null
        : RecommendationEntity(
            symbol: _toString(row['symbol']),
            marketBias: _nullableString(recommendationMap['marketBias']),
            signal: _nullableString(recommendationMap['signal']) ??
                _nullableString(
                    _toMap(recommendationMap['scoring'])?['mlSignal']),
            entry: _nullableDouble(recommendationMap['entry']),
            takeProfit: _nullableDouble(recommendationMap['takeProfit']),
            stopLoss: _nullableDouble(recommendationMap['stopLoss']),
            cutLoss: _nullableDouble(recommendationMap['cutLoss']),
            note: _nullableString(recommendationMap['note']),
          );

    final candlesRaw =
        row['candles'] is List ? row['candles'] as List : <dynamic>[];
    final candles =
        candlesRaw.whereType<Map<String, dynamic>>().map(_toCandle).toList();

    return MarketDataEntity(
      symbol: _toString(row['symbol']),
      closePrice: _toDouble(row['closePrice']),
      livePrice: _nullableDouble(row['livePrice']),
      rsi: _nullableDouble(indicators['rsi']),
      macdHistogram: _nullableDouble(indicators['macdHistogram']),
      provider: _nullableString(source['provider']),
      interval: _nullableString(source['interval']),
      lastUpdatedAt: _nullableString(row['lastUpdatedAt']),
      candles: candles,
      supports: _toDoubleList(supportResistance['supports']).isNotEmpty
          ? _toDoubleList(supportResistance['supports'])
          : _toDoubleList(supportResistance['supportLevels']),
      resistances: _toDoubleList(supportResistance['resistances']).isNotEmpty
          ? _toDoubleList(supportResistance['resistances'])
          : _toDoubleList(supportResistance['resistanceLevels']),
      nearestSupport: _nullableDouble(supportResistance['nearestSupport']) ??
          _nullableDouble(supportResistance['nearest_support']),
      nearestResistance:
          _nullableDouble(supportResistance['nearestResistance']) ??
              _nullableDouble(supportResistance['nearest_resistance']),
      chartRecommendation: recommendation,
    );
  }

  RecommendationEntity _toRecommendation(
      String symbol, Map<String, dynamic> row) {
    final strategies = _toMap(row['strategies']);
    final dayTrading = _toMap(strategies?['dayTrading']);
    return RecommendationEntity(
      symbol: symbol,
      marketBias: _nullableString(row['marketBias']),
      signal: _nullableString(dayTrading?['recommendation']) ??
          _nullableString(_toMap(row['scoring'])?['mlSignal']),
      entry: _nullableDouble(dayTrading?['entry']),
      takeProfit: _nullableDouble(dayTrading?['takeProfit']),
      stopLoss: _nullableDouble(dayTrading?['stopLoss']),
      cutLoss: _nullableDouble(dayTrading?['cutLoss']),
      note: _nullableString(dayTrading?['note']) ??
          _nullableString(row['disclaimer']),
    );
  }

  CandleEntity _toCandle(Map<String, dynamic> row) {
    final rawTs = row['timestamp'] ?? row['time'] ?? row['date'] ?? row['t'];
    return CandleEntity(
      timestamp: _toTimestamp(rawTs),
      open: _toDouble(row['open'] ?? row['o']),
      high: _toDouble(row['high'] ?? row['h']),
      low: _toDouble(row['low'] ?? row['l']),
      close: _toDouble(row['close'] ?? row['c']),
      volume: _toDouble(row['volume'] ?? row['v']),
    );
  }

  dynamic _unwrap(dynamic payload) {
    if (payload is List) {
      return payload;
    }

    if (payload is Map<String, dynamic>) {
      if (payload.containsKey('data') &&
          payload['data'] is Map<String, dynamic>) {
        final hasEnvelope = payload.containsKey('status') ||
            payload.containsKey('success') ||
            payload.containsKey('statusCode');
        if (hasEnvelope) {
          return payload['data'] as Map<String, dynamic>;
        }
      }
      return payload;
    }
    return <String, dynamic>{};
  }

  Map<String, dynamic>? _extractRecommendationMap(Map<String, dynamic> event) {
    final recommendation = _toMap(event['recommendation']);
    if (recommendation != null) {
      return recommendation;
    }

    final nestedData = _toMap(event['data']);
    final nestedRecommendation = _toMap(nestedData?['recommendation']);
    if (nestedRecommendation != null) {
      return nestedRecommendation;
    }

    final hasStrategies = _toMap(event['strategies']) != null;
    if (hasStrategies) {
      return event;
    }

    return null;
  }

  Map<String, dynamic>? _toMap(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value;
    }
    return null;
  }

  String _toString(dynamic value) => value?.toString() ?? '';

  String? _nullableString(dynamic value) {
    final parsed = value?.toString();
    if (parsed == null || parsed.isEmpty) {
      return null;
    }
    return parsed;
  }

  double _toDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  double? _nullableDouble(dynamic value) {
    if (value == null) {
      return null;
    }
    final parsed = _toDouble(value);
    return parsed;
  }

  int _toTimestamp(dynamic value) {
    if (value is int) {
      return value;
    }
    if (value is String) {
      final maybeInt = int.tryParse(value);
      if (maybeInt != null) {
        return maybeInt;
      }
      final parsed = DateTime.tryParse(value);
      if (parsed != null) {
        return parsed.millisecondsSinceEpoch;
      }
    }
    if (value is DateTime) {
      return value.millisecondsSinceEpoch;
    }
    return DateTime.now().millisecondsSinceEpoch;
  }

  List<double> _toDoubleList(dynamic value) {
    if (value is! List) {
      return <double>[];
    }

    return value
        .map((item) => _nullableDouble(item))
        .whereType<double>()
        .toList();
  }

  String _readError(DioException error) {
    if (error.response?.data is Map<String, dynamic>) {
      return (error.response?.data['message'] as String?) ??
          'Terjadi kesalahan';
    }
    return error.message ?? 'Terjadi kesalahan';
  }
}
