import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:waves/resources/assets/fonts/fonts.dart';
import 'package:waves/resources/routes/routes.dart';
import 'package:waves/resources/routes/route_names.dart';
import 'package:waves/view_model/player/player_controller.dart';
import 'package:waves/view_model/theme/theme_controller.dart';
import 'package:waves/resources/consts/colors.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  // Register controllers and other services after bindings are ready
  Get.put(PlayerController());
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeCtrl = Get.put(ThemeController());
    return Obx(
      () => GetMaterialApp(
        title: 'Waves',
        debugShowCheckedModeBanner: false,
        initialRoute: RouteNames.splash,
        getPages: AppRoutes.routes,
        themeMode: themeCtrl.mode,
        theme: ThemeData(
          brightness: Brightness.light,
          primaryColor: primaryLight,
          scaffoldBackgroundColor: bgColorLight,
          cardColor: surfaceLight,
          appBarTheme: const AppBarTheme(
            backgroundColor: appBarLight,
            elevation: 0,
            iconTheme: IconThemeData(color: blackColor),
          ),
          sliderTheme: SliderThemeData(
            thumbColor: sliderColor, // reaffirming slider color usage
            activeTrackColor: sliderColor,
          ),
          textTheme: const TextTheme(bodyMedium: TextStyle(color: blackColor)),
          fontFamily: FontAssets.Regular,
        ),
        darkTheme: ThemeData(
          brightness: Brightness.dark,
          primaryColor: primaryDark,
          scaffoldBackgroundColor: bgColorDark,
          cardColor: surfaceDark,
          appBarTheme: const AppBarTheme(
            backgroundColor: appBarDark,
            elevation: 0,
            iconTheme: IconThemeData(color: whiteColor),
          ),
          sliderTheme: SliderThemeData(
            thumbColor: sliderColor, // reaffirming slider color usage
            activeTrackColor: sliderColor,
          ),
          textTheme: const TextTheme(bodyMedium: TextStyle(color: whiteColor)),
          fontFamily: FontAssets.Regular,
        ),
      ),
    );
  }
}
