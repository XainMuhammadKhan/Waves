import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:waves/resources/assets/fonts/fonts.dart';
import 'package:waves/resources/consts/colors.dart';
import 'package:waves/resources/consts/text_style.dart';
import 'package:waves/resources/routes/route_names.dart';
import 'package:waves/view/player/player.dart';
import 'package:waves/view/search/search_view.dart';
import 'package:waves/view_model/player/player_controller.dart';
import 'package:waves/view_model/theme/theme_controller.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<PlayerController>();
    final themeCtrl = Get.find<ThemeController>();
    final iconColor = Theme.of(context).iconTheme.color ?? blackColor;
    final cardColor = Theme.of(context).cardColor;
    print(controller.songs);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        leading: Icon(Icons.sort_rounded, color: iconColor),
        actions: [
          IconButton(
            onPressed: () {
              Get.to(() => const SearchView());
            },
            icon: Icon(Icons.search_rounded, color: iconColor),
          ),
          IconButton(
            onPressed: () {
              if (themeCtrl != null) themeCtrl.toggle();
            },
            icon: Obx(() {
              final isDark = Get.find<ThemeController>().isDark.value;
              return Icon(
                isDark ? Icons.light_mode : Icons.dark_mode,
                color: iconColor,
              );
            }),
          ),
        ],
        title: Text(
          'Waves',
          style: ourStyle(family: FontAssets.Bold, size: 20, color: iconColor),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.songs.isEmpty) {
          print("No songs found");
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "No Songs Found",
                  style: ourStyle(
                    family: FontAssets.Regular,
                    size: 16,
                    color: Theme.of(context).brightness == Brightness.dark
                        ? whiteColor
                        : blackColor,
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  style: ButtonStyle(
                    backgroundColor: MaterialStateProperty.all(buttonColor),
                  ),
                  onPressed: () async {
                    // Trigger permission request again
                    await controller.init();
                  },
                  child: const Text('Grant permission'),
                ),
              ],
            ),
          );
        } else {
          print("Songs loaded: ${controller.songs.length}");
          return ListView.builder(
            itemCount: controller.songs.length,
            itemBuilder: (context, index) {
              final song = controller.songs[index];

              final artist =
                  (song.artist == null ||
                      song.artist!.trim().isEmpty ||
                      song.artist == '<unknown>')
                  ? 'Unknown Artist'
                  : song.artist!;
              return Container(
                margin: const EdgeInsets.only(bottom: 4),
                child: ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  tileColor: Theme.of(context).brightness == Brightness.dark
                      ? boxColorDark
                      : Theme.of(context).cardColor,
                  leading: QueryArtworkWidget(
                    id: song.id,
                    type: ArtworkType.AUDIO,
                    nullArtworkWidget: Icon(
                      Icons.music_note_rounded,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? whiteColor
                          : Theme.of(context).iconTheme.color,
                      size: 32,
                    ),
                  ),
                  isThreeLine: true,
                  title: Text(
                    song.displayNameWOExt,
                    maxLines: 3,
                    softWrap: true,
                    overflow: TextOverflow.ellipsis,
                    style: ourStyle(
                      family: FontAssets.Bold,
                      size: 14,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? whiteColor
                          : Theme.of(context).textTheme.bodyMedium?.color ??
                                blackColor,
                    ),
                  ),
                  subtitle: Text(
                    artist,
                    maxLines: 10,
                    overflow: TextOverflow.ellipsis,
                    style: ourStyle(
                      family: FontAssets.Regular,
                      size: 12,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? whiteColor
                          : Theme.of(context).textTheme.bodyMedium?.color ??
                                blackColor,
                    ),
                  ),
                  // no trailing button: tapping the tile navigates to Player
                  onTap: () {
                    try {
                      print(
                        '[HomeView] navigating to named route ${RouteNames.player}',
                      );
                      Get.toNamed(
                        RouteNames.player,
                        arguments: controller.songs[index],
                      );
                    } catch (e, st) {
                      print('[HomeView] Get.toNamed failed: $e');
                      print(st);
                      print('[HomeView] falling back to direct navigation');
                      Get.to(() => Player(data: song));
                    }
                  },
                ),
              );
            },
          );
        }
      }),
    );
  }
}
