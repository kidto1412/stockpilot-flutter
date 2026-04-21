import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../domain/entities/stock_analysis_entities.dart';
import '../controllers/market_watchlist_controller.dart';
import '../widgets/simple_candlestick_chart.dart';
import '../widgets/market_watchlist_card.dart';
import '../widgets/recommendation_list_card.dart';

class MarketWatchlistScannerScreen extends GetView<MarketWatchlistController> {
  const MarketWatchlistScannerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Card(
          child: Padding(
            padding: EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Watchlist & Recommendation Board',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                SizedBox(height: 4),
                Text('Halaman watchlist snapshot DB dan home recommendation.'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          color: const Color(0xFF0B1D28),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: Color(0xFF24495C)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Home Recommendation List',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                Obx(
                  () => Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _choice('DAILY', controller.style.value,
                          (v) => controller.style.value = v),
                      _choice('SWING', controller.style.value,
                          (v) => controller.style.value = v),
                      _choice('SCALPING', controller.style.value,
                          (v) => controller.style.value = v),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Obx(
                  () => Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _choice('COMBINED', controller.mode.value,
                          (v) => controller.mode.value = v),
                      _choice('MACD_STOCH', controller.mode.value,
                          (v) => controller.mode.value = v),
                      _choice('LIQUIDITY_SWEEP', controller.mode.value,
                          (v) => controller.mode.value = v),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Obx(
                  () => FilledButton(
                    onPressed: controller.loadingRecommendations.value
                        ? null
                        : controller.loadRecommendations,
                    child: controller.loadingRecommendations.value
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Refresh Recommendations'),
                  ),
                ),
                const SizedBox(height: 8),
                Obx(() {
                  final error = controller.recommendationError.value;
                  return error.isEmpty
                      ? const SizedBox.shrink()
                      : Text(error, style: const TextStyle(color: Colors.red));
                }),
                const SizedBox(height: 8),
                Obx(() {
                  final rows = controller.recommendations;
                  if (rows.isEmpty) {
                    return const Text('Belum ada data recommendations');
                  }

                  return Column(
                    children: rows
                        .take(12)
                        .map(
                          (item) => RecommendationListCard(
                            symbol: item.symbol,
                            score: item.score,
                            confidence: item.confidence,
                            action: item.action,
                            onTap: () =>
                                controller.openChartFromRecommendation(item),
                          ),
                        )
                        .toList(),
                  );
                }),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          color: const Color(0xFF0B1D28),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: Color(0xFF24495C)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Market Data Watchlist',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Obx(
                  () => FilledButton(
                    onPressed: controller.loadingWatchlist.value
                        ? null
                        : controller.loadWatchlist,
                    child: controller.loadingWatchlist.value
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Refresh Watchlist Snapshot'),
                  ),
                ),
                const SizedBox(height: 8),
                Obx(() {
                  final error = controller.watchlistError.value;
                  return error.isEmpty
                      ? const SizedBox.shrink()
                      : Text(error, style: const TextStyle(color: Colors.red));
                }),
                const SizedBox(height: 8),
                Obx(() {
                  final rows = controller.watchlist;
                  if (rows.isEmpty) {
                    return const Text('Belum ada data watchlist');
                  }

                  return Column(
                    children: rows
                        .take(30)
                        .map(
                          (item) => MarketWatchlistCard(
                            symbol: item.symbol,
                            closePrice: item.closePrice,
                            rsi: item.rsi,
                            provider: item.provider ?? 'DB',
                            onTap: () =>
                                controller.openChartFromWatchlist(item),
                          ),
                        )
                        .toList(),
                  );
                }),
              ],
            ),
          ),
        ),
        _buildChartModal(),
      ],
    );
  }

  Widget _buildChartModal() {
    return Obx(() {
      if (!controller.chartVisible.value) {
        return const SizedBox.shrink();
      }

      return Container(
        margin: const EdgeInsets.only(top: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF041014),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF24495C)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Native Trading Chart ${controller.chartSymbol.value}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: controller.closeChart,
                  child: const Text('Tutup'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _intervalChip('60m'),
                _intervalChip('4h'),
                _intervalChip('1d'),
                _intervalChip('1w'),
              ],
            ),
            const SizedBox(height: 10),
            Obx(() {
              if (controller.chartLoading.value) {
                return const SizedBox(
                  height: 220,
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              final List<CandleEntity> candles = controller.chartCandles;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SimpleCandlestickChart(candles: candles),
                  const SizedBox(height: 6),
                  Text(
                    'Candles: ${candles.length} • Interval: ${controller.chartInterval.value}',
                    style:
                        const TextStyle(color: Color(0xFF9ECCE0), fontSize: 12),
                  ),
                ],
              );
            }),
            const SizedBox(height: 10),
            Obx(() {
              final supports = controller.chartSupports;
              final resistances = controller.chartResistances;
              final nearestSupport = controller.chartNearestSupport.value;
              final nearestResistance = controller.chartNearestResistance.value;

              final hasSr = supports.isNotEmpty ||
                  resistances.isNotEmpty ||
                  nearestSupport != null ||
                  nearestResistance != null;

              if (!hasSr) {
                return const SizedBox.shrink();
              }

              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF0E2836),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFF275067)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Support & Resistance',
                      style: TextStyle(
                        color: Color(0xFFD9F4FF),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Nearest Support: ${_toMoneyNullable(nearestSupport)}',
                      style: const TextStyle(
                          color: Color(0xFFB8D9E7), fontSize: 12),
                    ),
                    Text(
                      'Nearest Resistance: ${_toMoneyNullable(nearestResistance)}',
                      style: const TextStyle(
                          color: Color(0xFFB8D9E7), fontSize: 12),
                    ),
                    if (supports.isNotEmpty)
                      Text(
                        'Top Supports: ${_toLevelList(supports)}',
                        style: const TextStyle(
                            color: Color(0xFFB8D9E7), fontSize: 12),
                      ),
                    if (resistances.isNotEmpty)
                      Text(
                        'Top Resistances: ${_toLevelList(resistances)}',
                        style: const TextStyle(
                            color: Color(0xFFB8D9E7), fontSize: 12),
                      ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 8),
            Obx(() {
              final recommendation = controller.chartRecommendation.value;
              if (recommendation == null) {
                return const SizedBox.shrink();
              }

              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF0E2836),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFF275067)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Recommendation ${recommendation.symbol}',
                      style: const TextStyle(
                        color: Color(0xFFD9F4FF),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Signal: ${recommendation.signal ?? '-'} | Bias: ${recommendation.marketBias ?? '-'}',
                      style: const TextStyle(
                          color: Color(0xFFB8D9E7), fontSize: 12),
                    ),
                    Text(
                      'Entry: ${_toMoneyNullable(recommendation.entry)} | TP: ${_toMoneyNullable(recommendation.takeProfit)}',
                      style: const TextStyle(
                          color: Color(0xFFB8D9E7), fontSize: 12),
                    ),
                    Text(
                      'SL: ${_toMoneyNullable(recommendation.stopLoss)} | Cut Loss: ${_toMoneyNullable(recommendation.cutLoss)}',
                      style: const TextStyle(
                          color: Color(0xFFB8D9E7), fontSize: 12),
                    ),
                    if ((recommendation.note ?? '').isNotEmpty)
                      Text(
                        recommendation.note!,
                        style: const TextStyle(
                            color: Color(0xFF93C5FD), fontSize: 12),
                      ),
                  ],
                ),
              );
            }),
            Obx(() {
              final err = controller.chartError.value;
              if (err.isEmpty) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(top: 8),
                child:
                    Text(err, style: const TextStyle(color: Colors.redAccent)),
              );
            }),
          ],
        ),
      );
    });
  }

  Widget _choice(
      String value, String selected, void Function(String value) onSelected) {
    return ChoiceChip(
      selected: selected == value,
      label: Text(value),
      onSelected: (_) => onSelected(value),
    );
  }

  Widget _intervalChip(String interval) {
    return Obx(() {
      final active = controller.chartInterval.value == interval;
      return ChoiceChip(
        selected: active,
        label: Text(interval),
        onSelected: (_) => controller.changeChartInterval(interval),
      );
    });
  }

  String _toMoneyNullable(double? value) {
    if (value == null) {
      return '-';
    }
    return value.toStringAsFixed(0);
  }

  String _toLevelList(List<double> values) {
    if (values.isEmpty) {
      return '-';
    }
    return values.take(3).map((value) => value.toStringAsFixed(0)).join(', ');
  }
}
