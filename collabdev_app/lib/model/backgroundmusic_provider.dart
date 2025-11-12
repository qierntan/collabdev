import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class BackgroundMusicProvider extends StatefulWidget {
  const BackgroundMusicProvider({super.key});

  static AudioPlayer get audioPlayer =>
      _BackgroundMusicProviderState._audioPlayer;

  @override
  _BackgroundMusicProviderState createState() =>
      _BackgroundMusicProviderState();
}

class _BackgroundMusicProviderState extends State<BackgroundMusicProvider>
    with WidgetsBindingObserver {
  static final AudioPlayer _audioPlayer = AudioPlayer(); // Singleton instance

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this); // Add observer for app lifecycle
    _playMusic();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this); // Remove observer
    _audioPlayer.stop(); // Stop music when widget is disposed
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      // App is in the background
      _audioPlayer.pause(); // Pause the music
    } else if (state == AppLifecycleState.resumed) {
      // App is back in the foreground
      _audioPlayer.resume(); // Resume the music
    }
  }

  void _playMusic() async {
    await _audioPlayer.setReleaseMode(ReleaseMode.loop); // Loop music
    await _audioPlayer.play(
      AssetSource('audio/sea.mp3'),
    ); // Play background music
  }

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink(); // Invisible widget
  }
}
