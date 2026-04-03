import 'package:flutter/material.dart';
import 'package:music/core/constants/design_constants.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:music/data/model/song.dart';
import 'package:music/ui/home/view_model.dart';
import 'package:music/ui/now_playing/playing.dart';

class DiscoveryTab extends StatefulWidget {
  const DiscoveryTab({super.key});

  @override
  State<DiscoveryTab> createState() => _DiscoveryTabState();
}

class _DiscoveryTabState extends State<DiscoveryTab> {
  final MusicAppViewModel _viewModel = MusicAppViewModel();
  List<Song> _allSongs = [];
  List<Song> _filteredSongs = [];
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _viewModel.loadSongs();
    _viewModel.songStream.stream.listen((songs) {
      if (mounted) {
        setState(() {
          _allSongs = songs;
        });
      }
    });
  }

  void _onSearchChanged(String query) {
    setState(() {
      _isSearching = query.isNotEmpty;
      _filteredSongs = _allSongs
          .where((song) =>
              song.title.toLowerCase().contains(query.toLowerCase()) ||
              song.artist.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Khám phá',
                    style: DesignConstants.titleStyle.copyWith(color: theme.colorScheme.onSurface),
                  ),
                  const SizedBox(height: 16),
                  _buildSearchBar(),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_isSearching) ...[
                      _buildSectionHeader('Kết quả tìm kiếm'),
                      const SizedBox(height: 16),
                      if (_filteredSongs.isEmpty)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 40),
                            child: Text(
                              'Không tìm thấy bài hát nào',
                              style: DesignConstants.subtitleStyle.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.5)),
                            ),
                          ),
                        )
                      else
                        _buildSongList(_filteredSongs),
                    ] else ...[
                      _buildSectionHeader('Thể loại'),
                      const SizedBox(height: 16),
                      _buildGenreGrid(),
                      const SizedBox(height: 32),
                      _buildSectionHeader('Xu hướng'),
                      const SizedBox(height: 16),
                      _buildTrendingList(),
                    ],
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: _onSearchChanged,
        style: TextStyle(color: theme.colorScheme.onSurface),
        decoration: InputDecoration(
          icon: Icon(LucideIcons.search, color: theme.colorScheme.onSurface.withOpacity(0.5), size: 20),
          hintText: 'Tìm kiếm bài hát, nghệ sĩ...',
          hintStyle: DesignConstants.subtitleStyle.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.5)),
          border: InputBorder.none,
          suffixIcon: _isSearching
              ? IconButton(
                  icon: Icon(Icons.close, color: theme.colorScheme.onSurface.withOpacity(0.5), size: 20),
                  onPressed: () {
                    _searchController.clear();
                    _onSearchChanged('');
                  },
                )
              : null,
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    final theme = Theme.of(context);
    return Text(
      title,
      style: DesignConstants.titleStyle.copyWith(fontSize: 18, color: theme.colorScheme.onSurface),
    );
  }

  Widget _buildSongList(List<Song> songs) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: songs.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final song = songs[index];
        return _buildSongItem(song);
      },
    );
  }

  Widget _buildSongItem(Song song) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface.withOpacity(0.5),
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
          style: DesignConstants.bodyStyle.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onSurface,
          ),
        ),
        subtitle: Text(
          song.artist,
          style: DesignConstants.subtitleStyle.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.6)),
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => NowPlaying(
                songs: _allSongs,
                playingSong: song,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildGenreGrid() {
    final genres = [
      {'name': 'Pop', 'color': const Color(0xFF673AB7)},
      {'name': 'EDM', 'color': const Color(0xFFE91E63)},
      {'name': 'Rock', 'color': const Color(0xFFFF9800)},
      {'name': 'Lo-fi', 'color': const Color(0xFF00BCD4)},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: genres.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 2.5,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemBuilder: (context, index) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                genres[index]['color'] as Color,
                (genres[index]['color'] as Color).withOpacity(0.6),
              ],
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: Text(
            genres[index]['name'] as String,
            style: DesignConstants.bodyStyle.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        );
      },
    );
  }

  Widget _buildTrendingList() {
    final theme = Theme.of(context);
    return Column(
      children: List.generate(_allSongs.length > 3 ? 3 : _allSongs.length, (index) {
        final song = _allSongs[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface.withOpacity(0.5),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Text(
                '#${index + 1}',
                style: DesignConstants.titleStyle.copyWith(
                  fontSize: 16,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      song.title,
                      style: DesignConstants.bodyStyle.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    Text(
                      song.artist,
                      style: DesignConstants.subtitleStyle.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.6)),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(LucideIcons.playCircle, color: theme.colorScheme.primary),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => NowPlaying(
                        songs: _allSongs,
                        playingSong: song,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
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
