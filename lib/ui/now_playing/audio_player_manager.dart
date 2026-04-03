import 'package:just_audio/just_audio.dart';
import 'package:music/data/model/song.dart';
import 'package:rxdart/rxdart.dart';
import 'dart:async';

class AudioPlayerManager {
  AudioPlayerManager._internal();
  static final AudioPlayerManager _instance = AudioPlayerManager._internal();
  factory AudioPlayerManager() => _instance;

  final player = AudioPlayer();
  Stream<DurationState>? _durationStateStream;
  Stream<DurationState> get durationState => _durationStateStream ?? const Stream.empty();

  final StreamController<Song?> _songController = StreamController<Song?>.broadcast();
  Stream<Song?> get currentSongStream => _songController.stream;
  Song? currentSong;
  String songUrl = '';
  final Set<String> favoriteIds = {};

  Timer? _sleepTimer;
  final StreamController<int?> _timerController = StreamController<int?>.broadcast();
  Stream<int?> get remainingTimeStream => _timerController.stream;

  void toggleFavorite(String id) {
    if (favoriteIds.contains(id)) {
      favoriteIds.remove(id);
    } else {
      favoriteIds.add(id);
    }
  }

  bool isFavorite(String id) => favoriteIds.contains(id);

  void prepare({bool isNewSong = false}) {
    _durationStateStream = Rx.combineLatest3<Duration, PlaybackEvent, Duration, DurationState>(
      player.positionStream,
      player.playbackEventStream,
      player.durationStream.map((duration) => duration ?? Duration.zero),
      (position, playbackEvent, duration) => DurationState(
        progress: position,
        buffered: playbackEvent.bufferedPosition,
        total: duration,
      ),
    );
    if (isNewSong) {
      player.setUrl(songUrl);
    }
  }

  void updateSong(Song song) {
    currentSong = song;
    songUrl = song.source;
    _songController.add(song);
    prepare(isNewSong: true);
  }

  void setSleepTimer(int minutes) {
    _sleepTimer?.cancel();
    if (minutes <= 0) {
      _timerController.add(null);
      return;
    }
    
    int remainingSeconds = minutes * 60;
    _timerController.add(remainingSeconds);
    
    _sleepTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      remainingSeconds--;
      _timerController.add(remainingSeconds);
      if (remainingSeconds <= 0) {
        player.pause();
        _sleepTimer?.cancel();
        _timerController.add(null);
      }
    });
  }

  void cancelSleepTimer() {
    _sleepTimer?.cancel();
    _timerController.add(null);
  }

  void dispose() {
    _sleepTimer?.cancel();
    player.dispose();
    _songController.close();
    _timerController.close();
  }
}

class DurationState {
  final Duration progress;
  final Duration buffered;
  final Duration? total;

  DurationState({required this.progress, required this.buffered, this.total});
}
