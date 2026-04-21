import 'package:equatable/equatable.dart';

class CandleEntity extends Equatable {
  const CandleEntity({
    required this.timestamp,
    required this.open,
    required this.high,
    required this.low,
    required this.close,
    required this.volume,
  });

  final int timestamp;
  final double open;
  final double high;
  final double low;
  final double close;
  final double volume;

  @override
  List<Object?> get props => [timestamp, open, high, low, close, volume];
}

class MarketRecommendationEntity extends Equatable {
  const MarketRecommendationEntity({
    required this.symbol,
    this.action,
    this.score,
    this.confidence,
    this.reasons = const <String>[],
    this.candles = const <CandleEntity>[],
  });

  final String symbol;
  final String? action;
  final double? score;
  final String? confidence;
  final List<String> reasons;
  final List<CandleEntity> candles;

  @override
  List<Object?> get props =>
      [symbol, action, score, confidence, reasons, candles];
}

class MarketDataEntity extends Equatable {
  const MarketDataEntity({
    required this.symbol,
    required this.closePrice,
    this.livePrice,
    this.rsi,
    this.macdHistogram,
    this.provider,
    this.interval,
    this.lastUpdatedAt,
    this.candles = const <CandleEntity>[],
    this.supports = const <double>[],
    this.resistances = const <double>[],
    this.nearestSupport,
    this.nearestResistance,
    this.chartRecommendation,
  });

  final String symbol;
  final double closePrice;
  final double? livePrice;
  final double? rsi;
  final double? macdHistogram;
  final String? provider;
  final String? interval;
  final String? lastUpdatedAt;
  final List<CandleEntity> candles;
  final List<double> supports;
  final List<double> resistances;
  final double? nearestSupport;
  final double? nearestResistance;
  final RecommendationEntity? chartRecommendation;

  @override
  List<Object?> get props => [
        symbol,
        closePrice,
        livePrice,
        rsi,
        macdHistogram,
        provider,
        interval,
        lastUpdatedAt,
        candles,
        supports,
        resistances,
        nearestSupport,
        nearestResistance,
        chartRecommendation,
      ];
}

class RecommendationEntity extends Equatable {
  const RecommendationEntity({
    required this.symbol,
    this.marketBias,
    this.signal,
    this.entry,
    this.takeProfit,
    this.stopLoss,
    this.cutLoss,
    this.note,
  });

  final String symbol;
  final String? marketBias;
  final String? signal;
  final double? entry;
  final double? takeProfit;
  final double? stopLoss;
  final double? cutLoss;
  final String? note;

  @override
  List<Object?> get props => [
        symbol,
        marketBias,
        signal,
        entry,
        takeProfit,
        stopLoss,
        cutLoss,
        note,
      ];
}

class TechnicalSnapshotEntity extends Equatable {
  const TechnicalSnapshotEntity({
    required this.symbol,
    required this.source,
    required this.snapshotAt,
    required this.rsi,
    required this.macd,
  });

  final String symbol;
  final String source;
  final String snapshotAt;
  final double rsi;
  final double macd;

  @override
  List<Object?> get props => [symbol, source, snapshotAt, rsi, macd];
}

class MarketEventEntity extends Equatable {
  const MarketEventEntity({
    required this.title,
    required this.symbol,
    required this.type,
    required this.source,
    required this.eventDate,
  });

  final String title;
  final String symbol;
  final String type;
  final String source;
  final String eventDate;

  @override
  List<Object?> get props => [title, symbol, type, source, eventDate];
}

class MarketSyncStatusEntity extends Equatable {
  const MarketSyncStatusEntity({
    required this.source,
    required this.status,
    required this.startedAt,
    this.finishedAt,
    this.message,
  });

  final String source;
  final String status;
  final String startedAt;
  final String? finishedAt;
  final String? message;

  @override
  List<Object?> get props => [source, status, startedAt, finishedAt, message];
}
