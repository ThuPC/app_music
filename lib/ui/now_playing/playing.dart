import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:music/data/model/song.dart';
import 'package:music/ui/now_playing/audio_player_manager.dart';
import 'package:audio_video_progress_bar/audio_video_progress_bar.dart';

import 'package:music/core/constants/design_constants.dart';
import 'package:lucide_icons/lucide_icons.dart';

class NowPlaying extends StatelessWidget {
  const NowPlaying({super.key, required this.playingSong, required this.songs});

  final Song playingSong;
  final List<Song> songs;

  @override
  Widget build(BuildContext context) {
    return NowPlayingPage(songs: songs, playingSong: playingSong);
  }
}

class NowPlayingPage extends StatefulWidget {
  const NowPlayingPage({
    super.key,
    required this.playingSong,
    required this.songs,
  });
  final Song playingSong;
  final List<Song> songs;
  @override
  State<NowPlayingPage> createState() => _NowPlayingPageState();
}

class _NowPlayingPageState extends State<NowPlayingPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _imageAnimaController;
  late AudioPlayerManager _audioPlayerManager;
  late int _selectedItemIndex;
  late Song _song;
  late double _currentAnimationPosition;
  bool _isShuffle = false;
  late LoopMode _loopMode;

  @override
  void initState() {
    super.initState();
    _currentAnimationPosition = 0.0;
    _song = widget.playingSong;
    _imageAnimaController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    );
    _audioPlayerManager = AudioPlayerManager();
    if (_audioPlayerManager.currentSong != _song) {
      _audioPlayerManager.updateSong(_song);
    } else {
      _audioPlayerManager.prepare(isNewSong: false);
    }
    _selectedItemIndex = widget.songs.indexOf(widget.playingSong);
    _loopMode = LoopMode.off;
    _listenToPlayerState();
  }

  void _listenToPlayerState() {
    _audioPlayerManager.player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        if (_loopMode == LoopMode.off && _selectedItemIndex == widget.songs.length - 1) {
          _pauseRotationAnim();
        } else if (_loopMode != LoopMode.one) {
          _setNextSong();
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenWidth = MediaQuery.of(context).size.width;
    const delta = 48;
    final radius = 24.0;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(LucideIcons.chevronDown, color: theme.colorScheme.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Đang phát',
          style: DesignConstants.bodyStyle.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onSurface,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () {},
            icon: Icon(LucideIcons.moreVertical, color: theme.colorScheme.onSurface),
          ),
        ],
      ),
      body: Container(
        padding: const EdgeInsets.symmetric(horizontal: DesignConstants.horizontalPadding),
        child: Column(
          children: [
            const SizedBox(height: 20),
            // Cover Art with Hero and Rotation
            Center(
              child: Hero(
                tag: 'album_art_${_song.id}',
                child: RotationTransition(
                  turns: Tween(begin: 0.0, end: 1.0).animate(_imageAnimaController),
                  child: Container(
                    width: screenWidth - delta,
                    height: screenWidth - delta,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(radius),
                      boxShadow: [
                        BoxShadow(
                          color: theme.colorScheme.primary.withOpacity(0.3),
                          blurRadius: 30,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(radius),
                      child: FadeInImage.assetNetwork(
                        placeholder: 'assets/ITunes_12.2_logo.png',
                        image: _song.image,
                        fit: BoxFit.cover,
                        imageErrorBuilder: (context, error, stackTrace) {
                          return Image.asset(
                            'assets/ITunes_12.2_logo.png',
                            fit: BoxFit.cover,
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 48),
            // Song Info
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _song.title,
                        style: DesignConstants.titleStyle.copyWith(
                          fontSize: 24,
                          color: theme.colorScheme.onSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _song.artist,
                        style: DesignConstants.subtitleStyle.copyWith(
                          fontSize: 16,
                          color: theme.colorScheme.onSurface.withOpacity(0.6),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () {
                    setState(() {
                      _audioPlayerManager.toggleFavorite(_song.id);
                    });
                  },
                  icon: Icon(
                    _audioPlayerManager.isFavorite(_song.id) ? LucideIcons.heart : LucideIcons.heart,
                    fill: _audioPlayerManager.isFavorite(_song.id) ? 1.0 : 0.0,
                    color: _audioPlayerManager.isFavorite(_song.id) ? Colors.red : theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            // Progress Bar
            _progressBar(),
            const SizedBox(height: 32),
            // Controls
            _mediaButtons(),
            const Spacer(),
            // Additional options
            Padding(
              padding: const EdgeInsets.only(bottom: 40),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  IconButton(
                    icon: Icon(LucideIcons.share2, color: theme.colorScheme.onSurface.withOpacity(0.5), size: 20),
                    onPressed: () {},
                  ),
                  IconButton(
                    icon: Icon(LucideIcons.listMusic, color: theme.colorScheme.onSurface.withOpacity(0.5), size: 20),
                    onPressed: () {},
                  ),
                  IconButton(
                    icon: Icon(LucideIcons.cast, color: theme.colorScheme.onSurface.withOpacity(0.5), size: 20),
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _imageAnimaController.dispose();
    super.dispose();
  }

  Widget _mediaButtons() {
    final theme = Theme.of(context);
    return SizedBox(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          MediaButtonControl(
            function: _setShuffle,
            icon: LucideIcons.shuffle,
            color: _getShuffleColor(),
            size: 24,
          ),
          MediaButtonControl(
            function: _setPrevSong,
            icon: LucideIcons.skipBack,
            color: theme.colorScheme.onSurface,
            size: 36,
          ),
          _playButton(),
          MediaButtonControl(
            function: _setNextSong,
            icon: LucideIcons.skipForward,
            color: theme.colorScheme.onSurface,
            size: 36,
          ),
          MediaButtonControl(
            function: _setRepeatOption,
            icon: _repeatingIcon(),
            color: _getRepeatingIconColor(),
            size: 24,
          ),
        ],
      ),
    );
  }

  StreamBuilder<DurationState> _progressBar() {
    final theme = Theme.of(context);
    return StreamBuilder<DurationState>(
      stream: _audioPlayerManager.durationState,
      builder: (context, snapshot) {
        final durationState = snapshot.data;
        final progress = durationState?.progress ?? Duration.zero;
        final buffered = durationState?.buffered ?? Duration.zero;
        final total = durationState?.total ?? Duration.zero;

        return ProgressBar(
          progress: progress,
          buffered: buffered,
          total: total,
          onSeek: _audioPlayerManager.player.seek,
          barHeight: 4.0,
          barCapShape: BarCapShape.round,
          baseBarColor: theme.colorScheme.onSurface.withOpacity(0.1),
          progressBarColor: theme.colorScheme.primary,
          bufferedBarColor: theme.colorScheme.onSurface.withOpacity(0.05),
          thumbColor: theme.colorScheme.onSurface,
          thumbGlowColor: theme.colorScheme.primary.withOpacity(0.3),
          thumbRadius: 6.0,
          timeLabelTextStyle: DesignConstants.subtitleStyle.copyWith(
            fontSize: 12,
            color: theme.colorScheme.onSurface.withOpacity(0.6),
          ),
        );
      },
    );
  }

  StreamBuilder<PlayerState> _playButton() {
    final theme = Theme.of(context);
    return StreamBuilder(
      stream: _audioPlayerManager.player.playerStateStream,
      builder: (context, snapshot) {
        final playState = snapshot.data;
        final processingSate = playState?.processingState;
        final playing = playState?.playing;
        if (processingSate == ProcessingState.loading ||
            processingSate == ProcessingState.buffering) {
          _pauseRotationAnim();
          return Container(
            margin: const EdgeInsets.all(8),
            width: 48,
            height: 48,
            child: CircularProgressIndicator(color: theme.colorScheme.primary),
          );
        } else if (playing != true) {
          return MediaButtonControl(
            function: () {
              _audioPlayerManager.player.play();
              _playRotationAnim();
            },
            icon: LucideIcons.play,
            color: theme.colorScheme.primary,
            size: 64,
          );
        } else if (processingSate != ProcessingState.completed) {
          _playRotationAnim();
          return MediaButtonControl(
            function: () {
              _audioPlayerManager.player.pause();
              _pauseRotationAnim();
            },
            icon: LucideIcons.pause,
            color: theme.colorScheme.primary,
            size: 64,
          );
        } else {
          if (processingSate == ProcessingState.completed) {
            _stopRotationAnim();
            _resetRotationAnim();
          }
          return MediaButtonControl(
            function: () {
              _audioPlayerManager.player.seek(Duration.zero);
              _resetRotationAnim();
              _playRotationAnim();
            },
            icon: LucideIcons.rotateCcw,
            color: theme.colorScheme.primary,
            size: 64,
          );
        }
      },
    );
  }

  void _setShuffle() {
    setState(() {
      _isShuffle = !_isShuffle;
    });
  }

  Color? _getShuffleColor() {
    final theme = Theme.of(context);
    return _isShuffle ? theme.colorScheme.primary : theme.colorScheme.onSurface.withOpacity(0.5);
  }

  void _setNextSong() {
    if (_isShuffle) {
      var random = Random();
      _selectedItemIndex = random.nextInt(widget.songs.length);
    } else if (_selectedItemIndex < widget.songs.length - 1) {
      ++_selectedItemIndex;
    } else if (_loopMode == LoopMode.all &&
        _selectedItemIndex == widget.songs.length - 1) {
      _selectedItemIndex = 0;
    }
    if (_selectedItemIndex > widget.songs.length) {
      _selectedItemIndex = _selectedItemIndex % widget.songs.length;
    }
    final nextSong = widget.songs[_selectedItemIndex];
    _audioPlayerManager.updateSong(nextSong);
    _resetRotationAnim();
    setState(() {
      _song = nextSong;
    });
  }

  void _setPrevSong() {
    if (_isShuffle) {
      var random = Random();
      _selectedItemIndex = random.nextInt(widget.songs.length);
    } else if (_selectedItemIndex > 0) {
      --_selectedItemIndex;
    } else if (_loopMode == LoopMode.all && _selectedItemIndex == 0) {
      _selectedItemIndex = widget.songs.length - 1;
    }
    if (_selectedItemIndex < 0) {
      _selectedItemIndex = (-1 * _selectedItemIndex) % widget.songs.length;
    }
    final nextSong = widget.songs[_selectedItemIndex];
    _audioPlayerManager.updateSong(nextSong);
    _resetRotationAnim();
    setState(() {
      _song = nextSong;
    });
  }

  void _setRepeatOption() {
    if (_loopMode == LoopMode.off) {
      _loopMode = LoopMode.one;
    } else if (_loopMode == LoopMode.one) {
      _loopMode = LoopMode.all;
    } else {
      _loopMode = LoopMode.off;
    }
    setState(() {
      _audioPlayerManager.player.setLoopMode(_loopMode);
    });
  }

  IconData _repeatingIcon() {
    return switch (_loopMode) {
      LoopMode.one => LucideIcons.repeat1,
      LoopMode.all => LucideIcons.repeat,
      _ => LucideIcons.repeat,
    };
  }

  Color? _getRepeatingIconColor() {
    final theme = Theme.of(context);
    return _loopMode == LoopMode.off ? theme.colorScheme.onSurface.withOpacity(0.5) : theme.colorScheme.primary;
  }

  void _playRotationAnim() {
    _imageAnimaController.forward(from: _currentAnimationPosition);
    _imageAnimaController.repeat();
  }

  void _pauseRotationAnim() {
    _stopRotationAnim();
    _currentAnimationPosition = _imageAnimaController.value;
  }

  void _stopRotationAnim() {
    _imageAnimaController.stop();
  }

  void _resetRotationAnim() {
    _currentAnimationPosition = 0.0;
    _imageAnimaController.value = _currentAnimationPosition;
  }
}

class MediaButtonControl extends StatefulWidget {
  const MediaButtonControl({
    super.key,
    required this.function,
    required this.icon,
    required this.color,
    required this.size,
  });
  final void Function()? function;
  final IconData icon;
  final double? size;
  final Color? color;

  @override
  State<StatefulWidget> createState() => _MediaButtonControlState();
}

class _MediaButtonControlState extends State<MediaButtonControl> {
  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: widget.function,
      icon: Icon(widget.icon),
      iconSize: widget.size,
      color: widget.color ?? Theme.of(context).colorScheme.primary,
    );
  }
}
