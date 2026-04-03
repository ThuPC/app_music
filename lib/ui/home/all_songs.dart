import 'package:flutter/material.dart';
import 'package:music/data/model/song.dart';
import 'package:music/core/constants/design_constants.dart';
import 'package:music/ui/now_playing/playing.dart';
import 'package:lucide_icons/lucide_icons.dart';

class AllSongsPage extends StatelessWidget {
  final List<Song> songs;

  const AllSongsPage({super.key, required this.songs});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DesignConstants.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(LucideIcons.chevronLeft, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Tất cả bài hát',
          style: DesignConstants.titleStyle.copyWith(fontSize: 20),
        ),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: songs.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final song = songs[index];
          return Container(
            decoration: BoxDecoration(
              color: DesignConstants.surfaceColor.withOpacity(0.5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: FadeInImage.assetNetwork(
                  placeholder: 'assets/ITunes_12.2_logo.png',
                  image: song.image,
                  width: 52,
                  height: 52,
                  fit: BoxFit.cover,
                  imageErrorBuilder: (context, error, stackTrace) {
                    return Image.asset(
                      'assets/ITunes_12.2_logo.png',
                      width: 52,
                      height: 52,
                      fit: BoxFit.cover,
                    );
                  },
                ),
              ),
              title: Text(
                song.title,
                style: DesignConstants.bodyStyle.copyWith(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                song.artist,
                style: DesignConstants.subtitleStyle,
              ),
              onTap: () {
                Navigator.push(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (context, animation, secondaryAnimation) {
                      return NowPlaying(
                        songs: songs,
                        playingSong: song,
                      );
                    },
                    transitionsBuilder: (context, animation, secondaryAnimation, child) {
                      return FadeTransition(opacity: animation, child: child);
                    },
                    transitionDuration: DesignConstants.defaultDuration,
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
