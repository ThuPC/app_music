import 'package:flutter/material.dart';
import 'package:music/ui/home/home.dart';

final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.dark);

void main() {
  runApp(const MusicAppWrapper());
}

class MusicAppWrapper extends StatelessWidget {
  const MusicAppWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (_, ThemeMode currentMode, __) {
        return MusicApp(themeMode: currentMode);
      },
    );
  }
}
