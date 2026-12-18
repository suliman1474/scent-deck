import 'package:get/get.dart';

class HomeController extends GetxController {
  final RxInt tabIndex = 0.obs;

  void switchTab(int index) {
    tabIndex.value = index;
  }
}