import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SubscriptionService extends GetxService {
  static const String _proKey = 'scent_deck_is_pro';

  final RxBool isPro = false.obs;

  Future<SubscriptionService> init() async {
    final prefs = await SharedPreferences.getInstance();
    isPro.value = prefs.getBool(_proKey) ?? false;
    return this;
  }

  Future<void> setPro(bool value) async {
    isPro.value = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_proKey, value);
  }
}