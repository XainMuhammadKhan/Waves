import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:waves/resources/consts/colors.dart';
import 'package:waves/resources/consts/text_style.dart';
import 'package:waves/view_model/player/player_controller.dart';

class Player extends StatefulWidget {
  final SongModel data;
  const Player({super.key, required this.data});

  @override
  State<Player> createState() => _PlayerState();
}

class _PlayerState extends State<Player> {
  late final PlayerController controller;
  final RxDouble _dragValue = 0.0.obs;
  final RxBool _isDragging = false.obs;
  final RxInt _lastPosUs = 0.obs;
  final RxDouble _smoothedPosUs = 0.0.obs;

  // Track current song data
  Rx<SongModel>? currentSong;

  String formatDuration(Duration d) {
    String two(int n) => n.toString().padLeft(2, '0');
    final minutes = two(d.inMinutes);
    final seconds = two(d.inSeconds % 60);
    return '$minutes:$seconds';
  }

  @override
  void initState() {
    super.initState();
    controller = Get.find<PlayerController>();
    currentSong = widget.data.obs;

    final index = controller.songs.indexWhere((s) => s.id == widget.data.id);
    final idx = index == -1 ? 0 : index;
    // only start playing if not already playing this exact track
    if (controller.playIndex.value != index) {
      controller.playSong(widget.data.uri, idx);
    }

    // Listen to playIndex changes and update current song
    ever(controller.playIndex, (index) {
      if (index >= 0 && index < controller.songs.length) {
        currentSong!.value = controller.songs[index];
        // Reset smoothing when song changes
        _smoothedPosUs.value = 0.0;
        _lastPosUs.value = 0;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Wait for currentSong to be initialized
    if (currentSong == null) {
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Obx(() {
      final currentSongData = currentSong!.value;
      final index = controller.songs.indexWhere(
        (s) => s.id == currentSongData.id,
      );
      final String artist =
          (currentSongData.artist == null ||
              (currentSongData.artist != null &&
                  currentSongData.artist!.trim().isEmpty) ||
              currentSongData.artist == '<unknown>')
          ? 'Unknown Artist'
          : currentSongData.artist!;

      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(),
        body: Padding(
          padding: const EdgeInsets.fromLTRB(8.0, 8.0, 8.0, 0.0),
          child: Column(
            children: [
              SizedBox(
                height: 300,
                width: 300,
                child: Container(
                  clipBehavior: Clip.antiAliasWithSaveLayer,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Theme.of(context).brightness == Brightness.dark
                        ? boxColorDark
                        : Theme.of(context).cardColor,
                  ),
                  alignment: Alignment.center,
                  child: QueryArtworkWidget(
                    id: currentSongData.id,
                    type: ArtworkType.AUDIO,
                    artworkHeight: double.infinity,
                    artworkWidth: double.infinity,
                    nullArtworkWidget: Icon(
                      Icons.music_note_rounded,
                      size: 48,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? whiteColor
                          : Theme.of(context).iconTheme.color,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 16),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        textAlign: TextAlign.center,
                        currentSongData.displayNameWOExt,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: ourStyle(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? whiteColor
                              : Theme.of(context).textTheme.bodyMedium?.color ??
                                    blackColor,
                          family: bold,
                          size: 20,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        artist,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: ourStyle(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? whiteColor
                              : Theme.of(context).textTheme.bodyMedium?.color ??
                                    blackColor,
                          family: regular,
                          size: 16,
                        ),
                      ),
                      SizedBox(height: 16),
                      Obx(() {
                        final pos = controller.position.value;
                        final dur = controller.duration.value ?? Duration.zero;
                        final totalUs = dur.inMicroseconds;
                        int posUs = pos.inMicroseconds;

                        // smoothing parameters
                        const double alpha = 0.3; // EMA factor
                        const int jitterThresholdUs = 250000; // 250 ms

                        if (!_isDragging.value) {
                          final diff = (posUs - _lastPosUs.value).abs();

                          if (posUs < _lastPosUs.value &&
                              diff < jitterThresholdUs) {
                            // Small backward jitter: ignore, keep current smoothed value
                          } else {
                            // Normal forward progress or legitimate seek: update smoothly
                            if (_smoothedPosUs.value == 0.0) {
                              _smoothedPosUs.value = posUs.toDouble();
                            } else {
                              _smoothedPosUs.value =
                                  (_smoothedPosUs.value * (1 - alpha)) +
                                  (posUs * alpha);
                            }
                          }
                          _lastPosUs.value = posUs;
                        }

                        final double normalizedFromPos = totalUs > 0
                            ? (_smoothedPosUs.value / totalUs)
                            : 0.0;
                        final normalized = _isDragging.value
                            ? _dragValue.value
                            : normalizedFromPos.clamp(0.0, 1.0);

                        // computed durations for display (respect dragging)
                        final displayPos = _isDragging.value && totalUs > 0
                            ? Duration(
                                microseconds: (_dragValue.value * totalUs)
                                    .round(),
                              )
                            : Duration(
                                microseconds: _smoothedPosUs.value.round(),
                              );

                        return Row(
                          children: [
                            SizedBox(
                              width: 50,
                              child: Text(
                                formatDuration(displayPos),
                                textAlign: TextAlign.left,
                                style: ourStyle(
                                  color:
                                      Theme.of(context).brightness ==
                                          Brightness.dark
                                      ? whiteColor
                                      : blackColor,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Slider(
                                thumbColor: sliderColor,
                                activeColor: sliderColor,
                                inactiveColor:
                                    Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? whiteColor.withOpacity(0.25)
                                    : blackColor,
                                min: 0.0,
                                max: 1.0,
                                value: normalized,
                                onChangeStart: (value) {
                                  _isDragging.value = true;
                                  _dragValue.value = value;
                                },
                                onChanged: (value) {
                                  _dragValue.value = value;
                                },
                                onChangeEnd: (value) {
                                  _isDragging.value = false;
                                  final us =
                                      (value * (totalUs > 0 ? totalUs : 0))
                                          .round();
                                  controller.seek(Duration(microseconds: us));
                                  // Reset smoothed position to avoid jump after seek
                                  _smoothedPosUs.value = us.toDouble();
                                },
                              ),
                            ),
                            SizedBox(
                              width: 50,
                              child: Text(
                                formatDuration(dur),
                                textAlign: TextAlign.right,
                                style: ourStyle(
                                  color:
                                      Theme.of(context).brightness ==
                                          Brightness.dark
                                      ? whiteColor
                                      : blackColor,
                                ),
                              ),
                            ),
                          ],
                        );
                      }),
                      SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          IconButton(
                            onPressed: () {
                              controller.previous();
                            },
                            icon: Icon(
                              color:
                                  Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? whiteColor
                                  : Theme.of(context).iconTheme.color,
                              size: 40,
                              Icons.skip_previous_rounded,
                            ),
                          ),
                          CircleAvatar(
                            radius: 35,
                            backgroundColor:
                                Theme.of(context).brightness == Brightness.dark
                                ? boxColorDark
                                : blackColor,
                            child: Transform.scale(
                              scale: 2.5,
                              child: Obx(() {
                                final playing = controller.isPlaying.value;
                                final playingThis =
                                    controller.playIndex.value == index &&
                                    playing;
                                return IconButton(
                                  onPressed: () {
                                    final idx = index == -1 ? 0 : index;
                                    if (playingThis) {
                                      controller.pause();
                                    } else if (controller.playIndex.value ==
                                        index) {
                                      // same track but currently paused -> resume
                                      controller.play();
                                    } else {
                                      controller.playSong(
                                        currentSongData.uri,
                                        idx,
                                      );
                                    }
                                  },
                                  icon: playingThis
                                      ? Icon(
                                          color: whiteColor,
                                          Icons.pause_rounded,
                                        )
                                      : Icon(
                                          color: whiteColor,
                                          Icons.play_arrow_rounded,
                                        ),
                                );
                              }),
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              controller.next();
                            },
                            icon: Icon(
                              color:
                                  Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? whiteColor
                                  : Theme.of(context).iconTheme.color,
                              size: 40,
                              Icons.skip_next_rounded,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
