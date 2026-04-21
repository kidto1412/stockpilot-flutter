import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/stock_analysis_app_controller.dart';
import 'market_watchlist_scanner_screen.dart';
import 'stock_analyzer_screen.dart';

class StockAnalysisAppPage extends GetView<StockAnalysisAppController> {
  const StockAnalysisAppPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF051215),
      appBar: AppBar(
        title: const Text('StockPilot Analyzer'),
        backgroundColor: const Color(0xFF051215),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Container(
            color: const Color(0xFF051215),
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
            child: Obx(
              () => Row(
                children: [
                  Expanded(
                      child: _MenuButton(
                          label: 'Analyzer',
                          active: controller.selectedPage.value == 'analyzer',
                          onTap: () => controller.switchTo('analyzer'))),
                  const SizedBox(width: 8),
                  Expanded(
                      child: _MenuButton(
                          label: 'Watchlist',
                          active: controller.selectedPage.value == 'watchlist',
                          onTap: () => controller.switchTo('watchlist'))),
                ],
              ),
            ),
          ),
          Expanded(
            child: Obx(
              () => controller.selectedPage.value == 'analyzer'
                  ? const StockAnalyzerScreen()
                  : const MarketWatchlistScannerScreen(),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  const _MenuButton({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
              color:
                  active ? const Color(0xFF38BDF8) : const Color(0xFF245365)),
          color: active ? const Color(0xFF124053) : const Color(0xFF0A202A),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: active ? const Color(0xFFECFEFF) : const Color(0xFFB7DCEA),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
