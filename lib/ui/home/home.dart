import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:music/data/model/song.dart';
import 'package:music/ui/discovery/discovery.dart';
import 'package:music/ui/home/view_model.dart';
import 'package:music/ui/now_playing/audio_player_manager.dart';
import 'package:music/ui/now_playing/playing.dart';
import 'package:music/ui/user/user.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:music/ui/home/widgets/mini_player.dart';

import 'package:music/core/constants/design_constants.dart';
import 'package:google_fonts/google_fonts.dart';

import '../setting/setting.dart';
import 'all_songs.dart';

class MusicApp extends StatelessWidget {
  final ThemeMode themeMode;
  const MusicApp({super.key, this.themeMode = ThemeMode.dark});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Music App',
      theme: DesignConstants.getLightTheme(),
      darkTheme: DesignConstants.getDarkTheme(),
      themeMode: themeMode,
      home: const MusicHomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class MusicHomePage extends StatefulWidget {
  const MusicHomePage({super.key});

  @override
  State<MusicHomePage> createState() => _MusicHomePageState();
}

class _MusicHomePageState extends State<MusicHomePage> {
  final List<Widget> _tabs = [
    const HomeTab(),
    const DiscoveryTab(),
    const AccountTab(),
    const SettingTab(),
  ];
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Stack(
        children: [
          CupertinoTabScaffold(
            tabBar: CupertinoTabBar(
              backgroundColor: theme.colorScheme.surface.withOpacity(0.8),
              activeColor: theme.colorScheme.primary,
              inactiveColor: theme.colorScheme.onSurface.withOpacity(0.5),
              items: const [
                BottomNavigationBarItem(icon: Icon(LucideIcons.home), label: 'Home'),
                BottomNavigationBarItem(
                  icon: Icon(LucideIcons.search),
                  label: 'Discovery',
                ),
                BottomNavigationBarItem(icon: Icon(LucideIcons.user), label: 'Account'),
                BottomNavigationBarItem(
                  icon: Icon(LucideIcons.settings),
                  label: 'Settings',
                ),
              ],
            ),
            tabBuilder: (BuildContext context, int index) {
              return _tabs[index];
            },
          ),
          const Positioned(
            bottom: 50, // Điều chỉnh để nằm trên CupertinoTabBar (thường cao ~50)
            left: 0,
            right: 0,
            child: MiniPlayer(),
          ),
        ],
      ),
    );
  }
}

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    return const HomeTabPage();
  }
}

class HomeTabPage extends StatefulWidget {
  const HomeTabPage({super.key});

  @override
  State<HomeTabPage> createState() => _HomeTabPageState();
}

class _HomeTabPageState extends State<HomeTabPage> {
  List<Song> songs = [];
  late MusicAppViewModel _viewModel;

  @override
  void initState() {
    _viewModel = MusicAppViewModel();
    _viewModel.loadSongs();
    observeData();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: getBody());
  }

  @override
  void dispose() {
    _viewModel.songStream.close();
    // AudioPlayerManager().dispose(); // Đừng dispose ở đây nếu MiniPlayer vẫn cần
    super.dispose();
  }

  Widget getBody() {
    bool showLoading = songs.isEmpty;
    if (showLoading) {
      return getProgressBar();
    } else {
      return SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 60),
            _buildHeader(),
            const SizedBox(height: 24),
            _buildSectionHeader('Nghe gần đây'),
            const SizedBox(height: 16),
            _buildQuickPicks(),
            const SizedBox(height: 32),
            _buildSectionHeader('Gợi ý cho bạn'),
            const SizedBox(height: 16),
            getListView(),
            const SizedBox(height: 120), // Khoảng trống cho MiniPlayer
          ],
        ),
      );
    }
  }

  Widget _buildHeader() {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Chào buổi chiều,',
              style: DesignConstants.subtitleStyle.copyWith(color: theme.colorScheme.onSurface),
            ),
            Text(
              'Người yêu nhạc 👋',
              style: DesignConstants.titleStyle.copyWith(fontSize: 22, color: theme.colorScheme.onSurface),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(LucideIcons.bell, size: 20, color: theme.colorScheme.onSurface),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: DesignConstants.titleStyle.copyWith(fontSize: 18, color: theme.colorScheme.onSurface),
        ),
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => AllSongsPage(songs: songs)),
            );
          },
          child: Text(
            'Xem tất cả',
            style: DesignConstants.subtitleStyle.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickPicks() {
    final theme = Theme.of(context);
    // Demo lưới 2x2
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: 4,
      itemBuilder: (context, index) {
        if (songs.length <= index) return const SizedBox();
        final song = songs[index];
        return GestureDetector(
          onTap: () => navigate(song),
          child: Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(8),
                    bottomLeft: Radius.circular(8),
                  ),
                  child: FadeInImage.assetNetwork(
                    placeholder: 'assets/ITunes_12.2_logo.png',
                    image: song.image,
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    song.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DesignConstants.bodyStyle.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget getProgressBar() {
    return const Center(child: CircularProgressIndicator());
  }

  Widget getListView() {
    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemBuilder: (context, position) {
        return getRow(position);
      },
      separatorBuilder: (context, index) {
        return const SizedBox(height: 8);
      },
      itemCount: songs.length > 5 ? 5 : songs.length, // Giới hạn demo
    );
  }

  Widget getRow(int index) {
    return _SongItemSection(parent: this, song: songs[index]);
  }

  void observeData()  {
    _viewModel.songStream.stream.listen((songList) {
      setState(() {
        songs.addAll(songList);
      });
    });
  }

  void showBottomSheet() {
    final theme = Theme.of(context);
    showModalBottomSheet(context: context, builder: (context){
      return ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        child: Container(
          height: 400,
          color: theme.colorScheme.surface,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text('Lựa chọn bài hát', style: theme.textTheme.titleLarge),
                const SizedBox(height: 20),
                ElevatedButton(
                    onPressed: ()=> Navigator.pop(context),
                    child: const Text('Đóng'))
              ],
            ),
          ),
        ),
      );
    });
  }
  void navigate(Song song) {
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
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
        transitionDuration: DesignConstants.defaultDuration,
      ),
    );
  }
}

class _SongItemSection extends StatelessWidget {
  const _SongItemSection({required this.parent, required this.song});
  final _HomeTabPageState parent;
  final Song song;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        leading: Hero(
          tag: 'list_art_${song.id}',
          child: ClipRRect(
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
        ),
        title: Text(
          song.title,
          style: DesignConstants.bodyStyle.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onSurface,
          ),
        ),
        subtitle: Text(
          song.artist,
          style: DesignConstants.subtitleStyle.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.6)),
        ),
        trailing: IconButton(
          icon: Icon(LucideIcons.moreHorizontal, color: theme.colorScheme.onSurface.withOpacity(0.5)),
          onPressed: () {
            parent.showBottomSheet();
          },
        ),
        onTap: () {
          parent.navigate(song);
        },
      ),
    );
  }
}
