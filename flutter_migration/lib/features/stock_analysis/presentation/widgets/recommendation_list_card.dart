import 'package:flutter/material.dart';

class RecommendationListCard extends StatelessWidget {
  final String symbol;
  final double? score;
  final String? confidence;
  final String? action;
  final VoidCallback? onTap;

  const RecommendationListCard({
    super.key,
    required this.symbol,
    this.score,
    this.confidence,
    this.action,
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
          'Score ${score?.toStringAsFixed(2) ?? '-'} • ${confidence ?? '-'}',
          style: const TextStyle(color: Color(0xFFBAE6FD)),
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFF0891B2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            action ?? '-',
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12),
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}
