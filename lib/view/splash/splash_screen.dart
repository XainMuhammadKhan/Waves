import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:waves/view_model/splash/splash_view_model.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    print('[SplashScreen] initState');
    if (!Get.isRegistered<SplashViewModel>()) {
      Get.put(SplashViewModel(), permanent: true);
      print('[SplashScreen] SplashViewModel registered');
    } else {
      print('[SplashScreen] SplashViewModel already registered');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? Colors.black : Colors.white,
      body: content(),
    );
  }

  Widget content() {
    return Center(
      child: Container(child: Lottie.asset('assets/lottie/splash.json')),
    );
  }
}
