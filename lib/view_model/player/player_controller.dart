import 'package:get/get.dart';
import 'package:just_audio/just_audio.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:permission_handler/permission_handler.dart';

class PlayerController extends GetxController {
  final OnAudioQuery _audioQuery = OnAudioQuery();
  final AudioPlayer audioPlayer = AudioPlayer();
  var playIndex = RxInt(-1);
  var isPlaying = false.obs;
  final songs = <SongModel>[].obs;
  final isLoading = true.obs;
  // playback position and total duration
  final Rxn<Duration> duration = Rxn<Duration>();
  var position = Duration.zero.obs;

  @override
  void onInit() {
    super.onInit();
    // subscribe to audio player state so UI stays in sync
    audioPlayer.playerStateStream.listen((state) {
      final playing = state.playing;
      isPlaying.value = playing;
      if (state.processingState == ProcessingState.completed) {
        // playback finished - auto play next
        next();
      }
    });

    audioPlayer.playingStream.listen((playing) {
      isPlaying.value = playing;
    });

    // publish position and duration for the UI
    audioPlayer.durationStream.listen((d) {
      duration.value = d;
    });

    audioPlayer.positionStream.listen((p) {
      position.value = p;
    });

    init();
  }

  playSong(String? uri, int index) async {
    if (uri == null) return;
    playIndex.value = index;
    try {
      print('[PlayerController] playSong uri=$uri index=$index');
      await audioPlayer.setAudioSource(AudioSource.uri(Uri.parse(uri)));
      await audioPlayer.play();
    } catch (e) {
      print("Error playing: $e");
      try {
        // print stacktrace when available
        throw e;
      } catch (st) {
        print(st);
      }

      // Fallback: try using file path from queried songs (some devices/plugins
      // return a content:// URI that ExoPlayer may not load; fall back to
      // the actual file path if available).
      try {
        if (index >= 0 && index < songs.length) {
          final fallbackPath = songs[index].data ?? songs[index].uri;
          if (fallbackPath != null && fallbackPath.isNotEmpty) {
            print(
              '[PlayerController] fallback trying file path: $fallbackPath',
            );
            await audioPlayer.setAudioSource(
              AudioSource.uri(Uri.file(fallbackPath)),
            );
            await audioPlayer.play();
            return;
          }
        }
      } catch (e2, st2) {
        print('Fallback error: $e2');
        print(st2);
      }

      print('Giving up playing track at index $index');
    }
  }

  /// Play next track in the list (wraps to start).
  Future<void> next() async {
    if (songs.isEmpty) return;
    final nextIndex = (playIndex.value + 1) % songs.length;
    final nextUri = songs[nextIndex].uri ?? songs[nextIndex].data;
    await playSong(nextUri, nextIndex);
  }

  /// Play previous track. If playback position > 3s, seek to start instead.
  Future<void> previous() async {
    if (songs.isEmpty) return;
    final currentPosMs = audioPlayer.position.inMilliseconds;
    if (currentPosMs > 3000) {
      await seek(Duration.zero);
      return;
    }
    int prevIndex = playIndex.value - 1;
    if (prevIndex < 0) prevIndex = songs.length - 1;
    final prevUri = songs[prevIndex].uri ?? songs[prevIndex].data;
    await playSong(prevUri, prevIndex);
  }

  Future<void> seek(Duration position) async {
    try {
      await audioPlayer.seek(position);
    } catch (e) {
      print('Error seeking: $e');
    }
  }

  Future<void> play() async {
    try {
      await audioPlayer.play();
    } catch (e) {
      print('Error playing: $e');
    }
  }

  Future<void> pause() async {
    try {
      await audioPlayer.pause();
    } catch (e) {
      print('Error pausing: $e');
    }
  }

  @override
  void onClose() {
    audioPlayer.dispose();
    super.onClose();
  }

  Future<void> init() async {
    isLoading(true);

    final granted = await _requestMediaPermission();
    if (!granted) {
      isLoading(false);
      return;
    }

    await _querySongs();
    isLoading(false);
  }

  Future<bool> _requestMediaPermission() async {
    // Android 13+ ONLY
    final status = await Permission.audio.status;

    if (!status.isGranted) {
      final res = await Permission.audio.request();
      if (!res.isGranted) return false;
    }

    // IMPORTANT: let plugin verify AFTER system permission
    final pluginGranted = await _audioQuery.permissionsStatus();
    if (!pluginGranted) {
      print('[PlayerController] plugin still denied');
      return false;
    }

    return true;
  }

  Future<void> _querySongs() async {
    try {
      final result = await _audioQuery.querySongs(
        uriType: UriType.EXTERNAL,
        ignoreCase: true,
        orderType: OrderType.ASC_OR_SMALLER,
      );

      songs.assignAll(result);
      print('Loaded ${result.length} songs');
    } catch (e) {
      print('Query failed: $e');
      songs.clear();
    }
  }
}
