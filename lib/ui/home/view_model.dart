import 'dart:async';

import 'package:music/data/model/song.dart';
import 'package:music/data/repository/repository.dart';

class MusicAppViewModel{
  StreamController<List<Song>> songStream = StreamController();

  void loadSongs(){
    final repository = DefaultRepository();
    repository.loadData().then((value)=>songStream.add(value!));
  }
}