import 'package:get/get.dart';
import 'package:waves/resources/routes/route_names.dart';
import 'package:waves/view/home/home_view.dart';
import 'package:waves/view/player/player.dart';
import 'package:waves/view/splash/splash_screen.dart';
import 'package:waves/view/search/search_view.dart';
import 'package:on_audio_query/on_audio_query.dart';

class AppRoutes {
  static final routes = <GetPage>[
    GetPage(
      name: RouteNames.splash,
      page: () => const SplashScreen(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 500),
    ),

    GetPage(
      name: RouteNames.home,
      page: () => const HomeView(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 500),
    ),

    GetPage(
      name: RouteNames.player,
      page: () {
        final SongModel song = Get.arguments as SongModel;
        return Player(data: song);
      },
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 500),
    ),
  ];
}
