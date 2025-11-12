import 'package:collabdev_app/model/backgroundmusic_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../model/playlist_provider.dart';
import 'package:flutter_translate/flutter_translate.dart';

class SongPage extends StatefulWidget {
  const SongPage({super.key});

  @override
  State<SongPage> createState() => _SongPageState();
}

class _SongPageState extends State<SongPage> {
  late final PlaylistProvider provider;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    provider = Provider.of<PlaylistProvider>(context, listen: false);
  }

  @override
  void dispose() {
    provider.pause();
    BackgroundMusicProvider.audioPlayer.resume();
    super.dispose();
  }

  // convert duration into min:seconds
  String formatTime(Duration duration) {
    String twoDigitSeconds = duration.inSeconds
        .remainder(60)
        .toString()
        .padLeft(2, '0');
    String formattedTime = "${duration.inMinutes}:$twoDigitSeconds";
    return formattedTime;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        provider.pause();
        BackgroundMusicProvider.audioPlayer.resume();
        return true;
      },
      child: Consumer<PlaylistProvider>(
        builder: (context, value, child) {
          final playlist = value.playlist;
          if (value.currentSongIndex == null || playlist.isEmpty) {
            return Scaffold(
              body: Center(
                child: Text(
                  translate('music.no_song'),
                  style: const TextStyle(
                    color: Colors.white,
                  ), // Text color updated
                ),
              ),
            );
          }

          final currentSong = playlist[value.currentSongIndex!];
          final moodColor = _getMoodColor(currentSong.songType);

          return Scaffold(
            body: Stack(
              children: [
                // Background Image
                Positioned.fill(
                  child: Image.asset(
                    'assets/images/backgroundImage.jpg',
                    fit: BoxFit.cover,
                  ),
                ),

                // Background Overlay
                Positioned.fill(
                  child: Container(
                    color: Colors.black.withOpacity(
                      0.3,
                    ), // Semi-transparent overlay
                  ),
                ),

                // Main Content
                SafeArea(
                  child: Column(
                    children: [
                      // Custom App Bar
                      Container(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              onPressed: () => Navigator.pop(context),
                              icon: const Icon(
                                Icons.arrow_back_ios,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              translate("music.now_playing"),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white, // Text color updated
                                letterSpacing: 1,
                              ),
                            ),
                            IconButton(
                              onPressed: () {},
                              icon: const Icon(
                                Icons.more_vert,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),

                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              const SizedBox(height: 30),
                              // Album Artwork
                              Container(
                                width: 200,
                                height: 200,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: moodColor.withOpacity(0.3),
                                      blurRadius: 20,
                                      offset: const Offset(0, 10),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(20),
                                  child: Image.asset(
                                    currentSong.albumArtImagePath,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),

                              const SizedBox(height: 40),

                              // Song Info
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      currentSong.songName,
                                      style: const TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        color:
                                            Colors.white, // Text color updated
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      currentSong.artistName,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        color:
                                            Colors
                                                .white70, // Text color updated
                                      ),
                                    ),
                                    const SizedBox(height: 30),

                                    // Progress Bar
                                    SliderTheme(
                                      data: SliderThemeData(
                                        trackHeight: 4,
                                        thumbShape: const RoundSliderThumbShape(
                                          enabledThumbRadius: 6,
                                        ),
                                        overlayShape:
                                            const RoundSliderOverlayShape(
                                              overlayRadius: 14,
                                            ),
                                        activeTrackColor: moodColor,
                                        inactiveTrackColor:
                                            const Color.fromARGB(
                                              255,
                                              160,
                                              159,
                                              159,
                                            ),
                                        thumbColor: moodColor,
                                        overlayColor: moodColor.withOpacity(
                                          0.2,
                                        ),
                                      ),
                                      child: Slider(
                                        min: 0,
                                        max:
                                            value.totalDuration.inSeconds
                                                .toDouble(),
                                        value:
                                            value.currentDuration.inSeconds
                                                .toDouble(),
                                        onChanged: (double double) {},
                                        onChangeEnd: (double double) {
                                          value.seek(
                                            Duration(seconds: double.toInt()),
                                          );
                                        },
                                      ),
                                    ),

                                    // Duration
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 24.0,
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            formatTime(value.currentDuration),
                                            style: const TextStyle(
                                              color:
                                                  Colors
                                                      .white, // Updated to white for better visibility
                                            ),
                                          ),
                                          Text(
                                            formatTime(value.totalDuration),
                                            style: const TextStyle(
                                              color:
                                                  Colors
                                                      .white, // Updated to white for better visibility
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    const SizedBox(height: 30),

                                    // Playback Controls
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceEvenly,
                                      children: [
                                        IconButton(
                                          iconSize: 40,
                                          icon: const Icon(Icons.skip_previous),
                                          onPressed: value.playPreviousSong,
                                          color:
                                              Colors
                                                  .white, // Icon color updated
                                        ),
                                        Container(
                                          decoration: BoxDecoration(
                                            color: moodColor,
                                            shape: BoxShape.circle,
                                            boxShadow: [
                                              BoxShadow(
                                                color: moodColor.withOpacity(
                                                  0.3,
                                                ),
                                                blurRadius: 15,
                                                offset: const Offset(0, 5),
                                              ),
                                            ],
                                          ),
                                          child: IconButton(
                                            iconSize: 50,
                                            icon: Icon(
                                              value.isPlaying
                                                  ? Icons.pause
                                                  : Icons.play_arrow,
                                              color: Colors.white,
                                            ),
                                            onPressed: value.pauseOrResume,
                                            padding: const EdgeInsets.all(12),
                                          ),
                                        ),
                                        IconButton(
                                          iconSize: 40,
                                          icon: const Icon(Icons.skip_next),
                                          onPressed: value.playNextSong,
                                          color:
                                              Colors
                                                  .white, // Icon color updated
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Color _getMoodColor(String mood) {
    switch (mood.toLowerCase()) {
      case 'happy':
        return Colors.amber;
      case 'sad':
        return Colors.blue;
      case 'angry':
        return Colors.red;
      default:
        return Colors.indigo;
    }
  }
}
