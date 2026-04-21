import 'package:flutter/material.dart';

class MarketWatchlistCard extends StatelessWidget {
  final String symbol;
  final double closePrice;
  final double? rsi;
  final String provider;
  final VoidCallback? onTap;

  const MarketWatchlistCard({
    super.key,
    required this.symbol,
    required this.closePrice,
    this.rsi,
    required this.provider,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF0B1E24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFF24495C)),
      ),
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        title: Text(
          symbol,
          style: const TextStyle(
            color: Color(0xFFE0F2FE),
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        subtitle: Text(
          'Close ${closePrice.toStringAsFixed(0)} • RSI ${rsi?.toStringAsFixed(2) ?? '-'}',
          style: const TextStyle(color: Color(0xFFBAE6FD)),
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFF0891B2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            provider,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12),
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}
