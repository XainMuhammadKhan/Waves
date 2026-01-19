import 'package:get/get.dart';
import 'package:waves/resources/routes/route_names.dart';

class SplashViewModel extends GetxController {
  bool _navigated = false;

  @override
  void onInit() {
    super.onInit();

    _handleAuthRouting();
  }

  Future<void> _handleAuthRouting() async {
    // Force splash screen to stay at least 2 seconds
    await Future.delayed(const Duration(seconds: 2));

    if (!_navigated) {
      _navigated = true;
      Get.offAllNamed(RouteNames.home);
    }
  }
}
