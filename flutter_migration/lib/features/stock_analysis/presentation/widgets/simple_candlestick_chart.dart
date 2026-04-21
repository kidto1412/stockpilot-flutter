import 'dart:math' as math;
import 'package:intl/intl.dart';

import 'package:flutter/material.dart';

import '../../domain/entities/stock_analysis_entities.dart';

class SimpleCandlestickChart extends StatelessWidget {
  const SimpleCandlestickChart({
    super.key,
    required this.candles,
    this.supports = const [],
    this.resistances = const [],
    this.height = 280,
  });

  final List<CandleEntity> candles;
  final List<double> supports;
  final List<double> resistances;
  final double height;

  @override
  Widget build(BuildContext context) {
    final data =
        candles.length > 120 ? candles.sublist(candles.length - 120) : candles;

    return Container(
      height: height,
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
      decoration: BoxDecoration(
        color: const Color(0xFF07141C),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF24495C)),
      ),
      child: CustomPaint(
        painter: _CandlestickPainter(data,
            supports: supports, resistances: resistances),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _CandlestickPainter extends CustomPainter {
  _CandlestickPainter(this.candles,
      {this.supports = const [], this.resistances = const []});

  final List<CandleEntity> candles;
  final List<double> supports;
  final List<double> resistances;

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = const Color(0xFF07141C);
    canvas.drawRect(Offset.zero & size, bgPaint);

    if (candles.isEmpty) {
      final textPainter = TextPainter(
        text: const TextSpan(
          text: 'Belum ada data candle',
          style: TextStyle(color: Color(0xFF8EBDC9), fontSize: 12),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(
        canvas,
        Offset((size.width - textPainter.width) / 2,
            (size.height - textPainter.height) / 2),
      );
      return;
    }

    final minLow = candles.map((e) => e.low).reduce(math.min);
    final maxHigh = candles.map((e) => e.high).reduce(math.max);
    final priceRange =
        (maxHigh - minLow).abs() < 0.0001 ? 1.0 : (maxHigh - minLow);

    const topPadding = 10.0;
    const bottomPadding = 18.0;
    const leftPadding = 8.0;
    const rightPadding = 8.0;
    final chartWidth = size.width - leftPadding - rightPadding;
    final chartHeight = size.height - topPadding - bottomPadding;

    final axisPaint = Paint()
      ..color = const Color(0xFF214659)
      ..strokeWidth = 1;

    // Draw horizontal grid lines and price labels (right axis)
    const priceStyle = TextStyle(color: Color(0xFF9ECCE0), fontSize: 10);
    final lastClose = candles.last.close;
    final lastCloseY =
        _mapY(lastClose, minLow, priceRange, topPadding, chartHeight);
    for (var i = 0; i <= 4; i++) {
      final y = topPadding + (chartHeight / 4) * i;
      canvas.drawLine(Offset(leftPadding, y),
          Offset(size.width - rightPadding, y), axisPaint);
      // Harga untuk label kanan
      final price = maxHigh - (priceRange / 4) * i;
      final priceText = price.toStringAsFixed(2);
      final textPainter = TextPainter(
        text: TextSpan(text: priceText, style: priceStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      // Tampilkan di kanan chart, geser sedikit ke kiri jika bertabrakan dengan label harga saat ini
      double labelX = size.width - rightPadding + 2;
      // Jika posisi grid dekat dengan harga saat ini, geser label grid sedikit ke kiri
      if ((y - lastCloseY).abs() < 14) {
        labelX -= 32;
      }
      textPainter.paint(
        canvas,
        Offset(labelX, y - textPainter.height / 2),
      );
    }

    // Garis dan label harga saham saat ini (close terakhir) dalam box warna
    final lastCandle = candles.last;
    final isBullish = lastCandle.close >= lastCandle.open;
    final boxColor =
        isBullish ? const Color(0xFF22C55E) : const Color(0xFFEF4444);
    final textColor = Colors.white;
    final borderColor = boxColor;
    final currentPricePaint = Paint()
      ..color = boxColor.withOpacity(0.7)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    // Garis horizontal harga saat ini
    // Tambahkan jarak antara box dan tepi card (misal 12px)
    const priceBoxMargin = 12.0;
    canvas.drawLine(
      Offset(leftPadding, lastCloseY),
      Offset(size.width - rightPadding - priceBoxMargin, lastCloseY),
      currentPricePaint,
    );
    // Format harga close dengan pemisah ribuan
    final formatter = NumberFormat.decimalPattern('id');
    final currentPriceText = formatter.format(lastClose);
    final currentPriceStyle = TextStyle(
        color: textColor,
        fontSize: 13,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.5);
    final currentPricePainter = TextPainter(
      text: TextSpan(text: currentPriceText, style: currentPriceStyle),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout();
    // Ukuran box
    final boxWidth = currentPricePainter.width + 18;
    final boxHeight = currentPricePainter.height + 6;
    final boxRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width - rightPadding - priceBoxMargin - boxWidth,
        lastCloseY - boxHeight / 2,
        boxWidth,
        boxHeight,
      ),
      const Radius.circular(6),
    );
    // Draw box
    final boxPaint = Paint()..color = boxColor;
    canvas.drawRRect(boxRect, boxPaint);
    // Draw border
    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawRRect(boxRect, borderPaint);
    // Draw text rata tengah di box
    currentPricePainter.paint(
      canvas,
      Offset(
        size.width -
            rightPadding -
            priceBoxMargin -
            boxWidth +
            (boxWidth - currentPricePainter.width) / 2,
        // ...existing code...
        lastCloseY - currentPricePainter.height / 2,
      ),
    );

    final candleSpace = chartWidth / candles.length;
    final candleWidth = (candleSpace * 0.55).clamp(2.0, 8.0);

    for (var i = 0; i < candles.length; i++) {
      final candle = candles[i];
      final x = leftPadding + candleSpace * i + candleSpace / 2;

      final highY =
          _mapY(candle.high, minLow, priceRange, topPadding, chartHeight);
      final lowY =
          _mapY(candle.low, minLow, priceRange, topPadding, chartHeight);
      final openY =
          _mapY(candle.open, minLow, priceRange, topPadding, chartHeight);
      final closeY =
          _mapY(candle.close, minLow, priceRange, topPadding, chartHeight);

      final bullish = candle.close >= candle.open;
      final color = bullish ? const Color(0xFF22C55E) : const Color(0xFFEF4444);

      final wickPaint = Paint()
        ..color = color
        ..strokeWidth = 1;
      canvas.drawLine(Offset(x, highY), Offset(x, lowY), wickPaint);

      final bodyTop = math.min(openY, closeY);
      final bodyBottom = math.max(openY, closeY);
      final bodyRect = Rect.fromLTRB(
        x - candleWidth / 2,
        bodyTop,
        x + candleWidth / 2,
        (bodyBottom - bodyTop).abs() < 1 ? bodyTop + 1 : bodyBottom,
      );
      final bodyPaint = Paint()..color = color;
      canvas.drawRect(bodyRect, bodyPaint);
    }

    // Draw support lines
    final supportPaint = Paint()
      ..color = const Color(0xFF38BDF8)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    for (final s in supports) {
      final y = _mapY(s, minLow, priceRange, topPadding, chartHeight);
      canvas.drawLine(
        Offset(leftPadding, y),
        Offset(size.width - rightPadding, y),
        supportPaint,
      );
    }

    // Draw resistance lines
    final resistancePaint = Paint()
      ..color = const Color(0xFFF472B6)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    for (final r in resistances) {
      final y = _mapY(r, minLow, priceRange, topPadding, chartHeight);
      canvas.drawLine(
        Offset(leftPadding, y),
        Offset(size.width - rightPadding, y),
        resistancePaint,
      );
    }

    // (Optional) Tetap tampilkan label min/max di kiri jika ingin
    // _drawText(canvas, maxHigh.toStringAsFixed(0), const Offset(8, 0), priceStyle);
    // _drawText(canvas, minLow.toStringAsFixed(0), Offset(8, size.height - 14), priceStyle);
  }

  static double _mapY(double value, double minLow, double range,
      double topPadding, double chartHeight) {
    final normalized = (value - minLow) / range;
    return topPadding + chartHeight - (normalized * chartHeight);
  }

  static void _drawText(
      Canvas canvas, String text, Offset offset, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _CandlestickPainter oldDelegate) {
    return oldDelegate.candles != candles;
  }
}
