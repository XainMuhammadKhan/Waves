import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:waves/resources/assets/fonts/fonts.dart';
import 'package:waves/resources/consts/colors.dart';
import 'package:waves/resources/consts/text_style.dart';
import 'package:waves/view/player/player.dart';
import 'package:waves/view_model/player/player_controller.dart';

class SearchView extends StatefulWidget {
  const SearchView({super.key});

  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView> {
  final TextEditingController _searchController = TextEditingController();
  final RxList<SongModel> _filteredSongs = <SongModel>[].obs;
  late final PlayerController _playerController;

  @override
  void initState() {
    super.initState();
    _playerController = Get.find<PlayerController>();
    _filteredSongs.value = _playerController.songs;
  }

  void _filterSongs(String query) {
    if (query.isEmpty) {
      _filteredSongs.value = _playerController.songs;
    } else {
      _filteredSongs.value = _playerController.songs.where((song) {
        final title = song.displayNameWOExt.toLowerCase();
        final artist = (song.artist ?? '').toLowerCase();
        final searchLower = query.toLowerCase();
        return title.contains(searchLower) || artist.contains(searchLower);
      }).toList();
    }
  }

  String _getArtistName(SongModel song) {
    if (song.artist == null ||
        song.artist!.trim().isEmpty ||
        song.artist == '<unknown>') {
      return 'Unknown Artist';
    }
    return song.artist!;
  }

  @override
  Widget build(BuildContext context) {
    final iconColor = Theme.of(context).iconTheme.color ?? blackColor;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Search songs...',
            border: InputBorder.none,
            hintStyle: TextStyle(color: iconColor.withOpacity(0.6)),
          ),
          style: TextStyle(color: iconColor),
          onChanged: _filterSongs,
        ),
        actions: [
          if (_searchController.text.isNotEmpty)
            IconButton(
              icon: Icon(Icons.clear, color: iconColor),
              onPressed: () {
                _searchController.clear();
                _filterSongs('');
              },
            ),
        ],
      ),
      body: Obx(() {
        if (_filteredSongs.isEmpty) {
          return Center(
            child: Text(
              'No songs found',
              style: ourStyle(
                family: FontAssets.Regular,
                size: 16,
                color: Theme.of(context).brightness == Brightness.dark
                    ? whiteColor
                    : blackColor,
              ),
            ),
          );
        }

        return ListView.builder(
          itemCount: _filteredSongs.length,
          itemBuilder: (context, index) {
            final song = _filteredSongs[index];
            final artist = _getArtistName(song);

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
                  maxLines: 2,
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
                  maxLines: 1,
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
                onTap: () {
                  Get.to(() => Player(data: song));
                },
              ),
            );
          },
        );
      }),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
