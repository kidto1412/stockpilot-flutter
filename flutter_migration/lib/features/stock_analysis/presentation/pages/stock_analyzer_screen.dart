import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../domain/entities/stock_analysis_entities.dart';
import '../controllers/stock_analyzer_controller.dart';
import '../widgets/simple_candlestick_chart.dart';

class StockAnalyzerScreen extends GetView<StockAnalyzerController> {
  Widget _tradingStyleCard(String value, String label) {
    return Obx(() {
      final selected = controller.selectedStyle.value.toUpperCase() == value;
      return GestureDetector(
        onTap: () => controller.selectedStyle.value = value.toLowerCase(),
        child: Container(
          margin: const EdgeInsets.only(right: 8),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? Colors.teal : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? Colors.teal : Colors.white24,
              width: 2,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : Colors.white70,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );
    });
  }

  const StockAnalyzerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _HeroCard(
          title: 'API-Powered Stock Recommendation',
          subtitle: 'Analisis real-time berbasis teknikal dan ML.',
        ),
        const SizedBox(height: 12),
        Obx(
          () => Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _modeChip('quick', 'Quick Scan'),
              _modeChip('manual', 'Manual'),
              _modeChip('market', 'Market Data'),
              _modeChip('intelligence', 'Market Intelligence'),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Obx(() {
          switch (controller.viewMode.value) {
            case 'manual':
              return _buildManualForm(context);
            case 'market':
              return _buildMarketForm(context);
            case 'intelligence':
              return _buildIntelligenceForm(context);
            default:
              return _buildQuickForm(context);
          }
        }),
        _buildChartModal(),
      ],
    );
  }

  Widget _buildQuickForm(BuildContext context) {
    return Card(
      color: const Color(0xFF0B1F18),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFF23543F)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Quick Scan',
                style: TextStyle(
                    fontWeight: FontWeight.w700, color: Colors.white)),
            const SizedBox(height: 10),
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _tradingStyleCard('DAILY', 'Day Trading'),
                  _tradingStyleCard('SWING', 'Swing Trading'),
                  _tradingStyleCard('SCALPING', 'Scalping'),
                ],
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: controller.quickSymbolController,
              decoration: const InputDecoration(
                labelText: 'Symbol',
                labelStyle: TextStyle(color: Colors.white70),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.white24),
                ),
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.white),
                ),
              ),
              style: const TextStyle(color: Colors.white),
              textCapitalization: TextCapitalization.characters,
            ),
            const SizedBox(height: 8),
            Obx(() {
              final error = controller.quickError.value;
              return error.isEmpty
                  ? const SizedBox.shrink()
                  : Text(error, style: const TextStyle(color: Colors.red));
            }),
            const SizedBox(height: 8),
            Obx(
              () => FilledButton(
                onPressed: controller.quickLoading.value
                    ? null
                    : () => controller.quickScan(),
                child: controller.quickLoading.value
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Scan & Analyze'),
              ),
            ),
            const SizedBox(height: 10),
            Obx(() => _RecommendationCard(
                data: controller.quickRecommendation.value)),
            const SizedBox(height: 8),
            FilledButton.tonal(
              onPressed: () => controller.openChartForSymbol(
                controller.quickSymbolController.text,
                interval: '60m',
              ),
              child: const Text('Buka Native Chart'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildManualForm(BuildContext context) {
    return Card(
      color: const Color(0xFF0B1F18),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFF23543F)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Manual Recommendation',
                style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            TextField(
                controller: controller.manualSymbolController,
                decoration: const InputDecoration(
                  labelText: 'Symbol',
                  labelStyle: TextStyle(color: Colors.white70),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.white24),
                  ),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.white),
                  ),
                ),
                style: const TextStyle(color: Colors.white)),
            const SizedBox(height: 8),
            TextField(
                controller: controller.manualPriceController,
                decoration: const InputDecoration(
                  labelText: 'Close Price',
                  labelStyle: TextStyle(color: Colors.white70),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.white24),
                  ),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.white),
                  ),
                ),
                style: const TextStyle(color: Colors.white),
                keyboardType: TextInputType.number),
            const SizedBox(height: 8),
            TextField(
                controller: controller.manualRsiController,
                decoration: const InputDecoration(
                  labelText: 'RSI',
                  labelStyle: TextStyle(color: Colors.white70),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.white24),
                  ),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.white),
                  ),
                ),
                style: const TextStyle(color: Colors.white),
                keyboardType: TextInputType.number),
            const SizedBox(height: 8),
            TextField(
                controller: controller.manualMacdController,
                decoration: const InputDecoration(
                  labelText: 'MACD Histogram',
                  labelStyle: TextStyle(color: Colors.white70),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.white24),
                  ),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.white),
                  ),
                ),
                style: const TextStyle(color: Colors.white),
                keyboardType: TextInputType.number),
            const SizedBox(height: 8),
            TextField(
                controller: controller.manualVolumeController,
                decoration: const InputDecoration(
                  labelText: 'Volume Ratio',
                  labelStyle: TextStyle(color: Colors.white70),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.white24),
                  ),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.white),
                  ),
                ),
                style: const TextStyle(color: Colors.white),
                keyboardType: TextInputType.number),
            const SizedBox(height: 8),
            Obx(
              () => DropdownButtonFormField<String>(
                value: controller.manualLiquidity.value,
                items: const [
                  DropdownMenuItem(value: 'BULLISH', child: Text('BULLISH')),
                  DropdownMenuItem(value: 'BEARISH', child: Text('BEARISH')),
                  DropdownMenuItem(value: 'NONE', child: Text('NONE')),
                ],
                onChanged: (value) =>
                    controller.manualLiquidity.value = value ?? 'BULLISH',
                decoration: const InputDecoration(labelText: 'Liquidity Sweep'),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
                controller: controller.manualBidOfferController,
                decoration: const InputDecoration(
                  labelText: 'Bid-Offer Imbalance',
                  labelStyle: TextStyle(color: Colors.white70),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.white24),
                  ),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.white),
                  ),
                ),
                style: const TextStyle(color: Colors.white),
                keyboardType: TextInputType.number),
            const SizedBox(height: 8),
            TextField(
                controller: controller.manualEma20Controller,
                decoration: const InputDecoration(
                  labelText: 'EMA20',
                  labelStyle: TextStyle(color: Colors.white70),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.white24),
                  ),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.white),
                  ),
                ),
                style: const TextStyle(color: Colors.white),
                keyboardType: TextInputType.number),
            const SizedBox(height: 8),
            TextField(
                controller: controller.manualEma50Controller,
                decoration: const InputDecoration(
                  labelText: 'EMA50',
                  labelStyle: TextStyle(color: Colors.white70),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.white24),
                  ),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.white),
                  ),
                ),
                style: const TextStyle(color: Colors.white),
                keyboardType: TextInputType.number),
            const SizedBox(height: 8),
            TextField(
                controller: controller.manualForeignFlowController,
                decoration: const InputDecoration(
                  labelText: 'Foreign Flow (Billion)',
                  labelStyle: TextStyle(color: Colors.white70),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.white24),
                  ),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.white),
                  ),
                ),
                style: const TextStyle(color: Colors.white),
                keyboardType: TextInputType.number),
            const SizedBox(height: 8),
            TextField(
                controller: controller.manualBrokerFlowController,
                decoration: const InputDecoration(
                  labelText: 'Top3 Broker Net Buy (Billion)',
                  labelStyle: TextStyle(color: Colors.white70),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.white24),
                  ),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.white),
                  ),
                ),
                style: const TextStyle(color: Colors.white),
                keyboardType: TextInputType.number),
            const SizedBox(height: 8),
            Obx(() {
              final error = controller.manualError.value;
              return error.isEmpty
                  ? const SizedBox.shrink()
                  : Text(error, style: const TextStyle(color: Colors.red));
            }),
            const SizedBox(height: 8),
            Obx(
              () => FilledButton(
                onPressed: controller.manualLoading.value
                    ? null
                    : controller.generateManualRecommendation,
                child: controller.manualLoading.value
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Generate Recommendation'),
              ),
            ),
            const SizedBox(height: 10),
            Obx(() => _RecommendationCard(
                data: controller.manualRecommendation.value)),
            const SizedBox(height: 8),
            FilledButton.tonal(
              onPressed: () => controller.openChartForSymbol(
                controller.manualSymbolController.text,
                interval: '60m',
              ),
              child: const Text('Buka Native Chart'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMarketForm(BuildContext context) {
    return Card(
      color: const Color(0xFF0B1F18),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFF23543F)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Market Data',
                style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            TextField(
                controller: controller.marketSymbolController,
                decoration: const InputDecoration(
                  labelText: 'Symbol',
                  labelStyle: TextStyle(color: Colors.white70),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.white24),
                  ),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.white),
                  ),
                ),
                style: const TextStyle(color: Colors.white)),
            const SizedBox(height: 8),
            Obx(() {
              final error = controller.marketError.value;
              return error.isEmpty
                  ? const SizedBox.shrink()
                  : Text(error, style: const TextStyle(color: Colors.red));
            }),
            const SizedBox(height: 8),
            Obx(
              () => FilledButton(
                onPressed: controller.marketLoading.value
                    ? null
                    : controller.fetchMarketData,
                child: controller.marketLoading.value
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Fetch Market Data'),
              ),
            ),
            const SizedBox(height: 10),
            Obx(() {
              final data = controller.marketData.value;
              if (data == null) {
                return const SizedBox.shrink();
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${data.symbol} • ${data.provider ?? '-'}',
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text(
                      'Last Price: ${_toMoney(data.livePrice ?? data.closePrice)}'),
                  Text(
                      'RSI: ${_toFixed(data.rsi)} | MACD Hist: ${_toFixed(data.macdHistogram)}'),
                  Text(
                      'Interval: ${data.interval ?? '-'} • Candles: ${data.candles.length}'),
                ],
              );
            }),
            const SizedBox(height: 10),
            const Text('Realtime SSE Stream',
                style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: FilledButton.tonal(
                    onPressed: controller.startRealtimeStream,
                    child: const Text('Start Stream'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.tonal(
                    onPressed: controller.stopRealtimeStream,
                    child: const Text('Stop Stream'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Obx(() =>
                Text('Status: ${controller.streamStatus.value.toUpperCase()}')),
            Obx(() {
              if (controller.reconnectAttempt <= 0) {
                return const SizedBox.shrink();
              }
              return Text('Reconnect attempt: ${controller.reconnectAttempt}');
            }),
            Obx(() {
              final msg = controller.streamMessage.value;
              if (msg.isEmpty) {
                return const SizedBox.shrink();
              }
              return Text(msg);
            }),
            Obx(() {
              final err = controller.streamError.value;
              if (err.isEmpty) {
                return const SizedBox.shrink();
              }
              return Text(err, style: const TextStyle(color: Colors.red));
            }),
            Obx(() {
              final update = controller.streamLastUpdateAt.value;
              if (update.isEmpty) {
                return const SizedBox.shrink();
              }
              return Text('Update terakhir: $update');
            }),
            const SizedBox(height: 10),
            Obx(() => _RecommendationCard(
                data: controller.marketRecommendation.value)),
            const SizedBox(height: 8),
            FilledButton.tonal(
              onPressed: () => controller.openChartForSymbol(
                controller.marketSymbolController.text,
                interval: '60m',
              ),
              child: const Text('Buka Native Chart'),
            ),
          ],
        ),
      ),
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
                final List<double> supports = controller.chartSupports;
                final List<double> resistances = controller.chartResistances;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SimpleCandlestickChart(
                      candles: candles,
                      supports: supports,
                      resistances: resistances,
                    ),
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

  Widget _buildIntelligenceForm(BuildContext context) {
    return Card(
      color: const Color(0xFF0B1F18),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFF23543F)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Market Intelligence',
                style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            TextField(
                controller: controller.intelSymbolController,
                decoration: const InputDecoration(
                  labelText: 'Symbol (opsional)',
                  labelStyle: TextStyle(color: Colors.white70),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.white24),
                  ),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.white),
                  ),
                ),
                style: const TextStyle(color: Colors.white)),
            const SizedBox(height: 8),
            TextField(
                controller: controller.intelSourceController,
                decoration: const InputDecoration(
                  labelText: 'Source (opsional)',
                  labelStyle: TextStyle(color: Colors.white70),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.white24),
                  ),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.white),
                  ),
                ),
                style: const TextStyle(color: Colors.white)),
            const SizedBox(height: 8),
            TextField(
                controller: controller.intelFromController,
                decoration: const InputDecoration(
                  labelText: 'From (YYYY-MM-DD)',
                  labelStyle: TextStyle(color: Colors.white70),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.white24),
                  ),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.white),
                  ),
                ),
                style: const TextStyle(color: Colors.white)),
            const SizedBox(height: 8),
            TextField(
                controller: controller.intelToController,
                decoration: const InputDecoration(
                  labelText: 'To (YYYY-MM-DD)',
                  labelStyle: TextStyle(color: Colors.white70),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.white24),
                  ),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.white),
                  ),
                ),
                style: const TextStyle(color: Colors.white)),
            const SizedBox(height: 8),
            TextField(
                controller: controller.intelLimitController,
                decoration: const InputDecoration(
                  labelText: 'Limit',
                  labelStyle: TextStyle(color: Colors.white70),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.white24),
                  ),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.white),
                  ),
                ),
                style: const TextStyle(color: Colors.white),
                keyboardType: TextInputType.number),
            const SizedBox(height: 8),
            Obx(
              () => DropdownButtonFormField<String>(
                value: controller.intelEventType.value,
                items: const [
                  DropdownMenuItem(
                      value: 'OFFICIAL_NEWS', child: Text('OFFICIAL_NEWS')),
                  DropdownMenuItem(
                      value: 'CORPORATE_ACTION',
                      child: Text('CORPORATE_ACTION')),
                ],
                onChanged: (value) =>
                    controller.intelEventType.value = value ?? 'OFFICIAL_NEWS',
                decoration: const InputDecoration(labelText: 'Type Event'),
              ),
            ),
            const SizedBox(height: 8),
            Obx(() {
              final error = controller.intelError.value;
              return error.isEmpty
                  ? const SizedBox.shrink()
                  : Text(error, style: const TextStyle(color: Colors.red));
            }),
            const SizedBox(height: 8),
            Obx(
              () => FilledButton(
                onPressed: controller.intelLoading.value
                    ? null
                    : controller.loadMarketIntelligence,
                child: controller.intelLoading.value
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Load Market Intelligence'),
              ),
            ),
            const SizedBox(height: 10),
            Obx(
              () => Text(
                  'Technical Snapshot: ${controller.technicalSnapshots.length} data'),
            ),
            Obx(
              () =>
                  Text('Market Events: ${controller.marketEvents.length} data'),
            ),
            Obx(
              () => Text('Sync Status: ${controller.syncStatuses.length} data'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _modeChip(String mode, String label) {
    final selected = controller.viewMode.value == mode;
    return ChoiceChip(
      selected: selected,
      label: Text(label),
      onSelected: (_) {
        controller.viewMode.value = mode;
      },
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

  String _toMoney(double value) {
    return 'IDR ${value.toStringAsFixed(0)}';
  }

  String _toFixed(double? value) {
    if (value == null) {
      return '-';
    }
    return value.toStringAsFixed(2);
  }

  String _toMoneyNullable(double? value) {
    if (value == null) {
      return '-';
    }
    return _toMoney(value);
  }

  String _toLevelList(List<double> values) {
    if (values.isEmpty) {
      return '-';
    }
    return values.take(3).map((value) => value.toStringAsFixed(0)).join(', ');
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF0B1E24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFF1D3F47)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 6),
            Text(subtitle, style: const TextStyle(color: Colors.white)),
          ],
        ),
      ),
    );
  }
}

class _RecommendationCard extends StatelessWidget {
  const _RecommendationCard({required this.data});

  final dynamic data;

  @override
  Widget build(BuildContext context) {
    if (data == null) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.teal.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Symbol: ${data.symbol}',
              style: const TextStyle(fontWeight: FontWeight.w700)
                  .copyWith(color: Colors.white)),
          Text(
              'Signal: ${data.signal ?? '-'} • Bias: ${data.marketBias ?? '-'}'),
          Text(
              'Entry: ${data.entry?.toStringAsFixed(0) ?? '-'} • TP: ${data.takeProfit?.toStringAsFixed(0) ?? '-'}',
              style: const TextStyle(fontWeight: FontWeight.w700)
                  .copyWith(color: Colors.white)),
          Text(
              'SL: ${data.stopLoss?.toStringAsFixed(0) ?? '-'} • Cut: ${data.cutLoss?.toStringAsFixed(0) ?? '-'}',
              style: const TextStyle(fontWeight: FontWeight.w700)
                  .copyWith(color: Colors.white)),
          if ((data.note ?? '').toString().isNotEmpty)
            Text(data.note!,
                style: const TextStyle(fontWeight: FontWeight.w700)
                    .copyWith(color: Colors.white)),
        ],
      ),
    );
  }
}
