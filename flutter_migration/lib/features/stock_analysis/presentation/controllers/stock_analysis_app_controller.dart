import 'package:get/get.dart';

class StockAnalysisAppController extends GetxController {
  final selectedPage = 'analyzer'.obs;

  void switchTo(String page) {
    selectedPage.value = page;
  }
}
