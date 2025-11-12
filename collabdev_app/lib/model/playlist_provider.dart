import 'package:audioplayers/audioplayers.dart';
import 'package:collabdev_app/entity/song.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';

class PlaylistProvider extends ChangeNotifier with WidgetsBindingObserver {
  final Map<String, List<Song>> _playlists = {
    'happy': [
      Song(
        songId: 'H1',
        songName: 'JustIgnore',
        artistName: 'Jason',
        albumArtImagePath: 'assets/images/happy/happy1.jpeg',
        audioPath: 'audio/happy/happy1.mp3',
        songType: 'happy',
      ),
      Song(
        songId: 'H2',
        songName: 'Don\'t know why',
        artistName: 'Nelson',
        albumArtImagePath: 'assets/images/happy/happy2.jpeg',
        audioPath: 'audio/happy/happy2.mp3',
        songType: 'happy',
      ),
    ],
    'sad': [
      Song(
        songId: 'S1',
        songName: 'Always you',
        artistName: 'Sim',
        albumArtImagePath: 'assets/images/sad/sad1.jpeg',
        audioPath: 'audio/sad/sad1.mp3',
        songType: 'sad',
      ),
      Song(
        songId: 'S2',
        songName: 'Not everything have a reason',
        artistName: 'Johny',
        albumArtImagePath: 'assets/images/sad/sad2.jpeg',
        audioPath: 'audio/sad/sad2.mp3',
        songType: 'sad',
      ),
    ],
    'angry': [
      Song(
        songId: 'A1',
        songName: 'Don\'t ask',
        artistName: 'Sam',
        albumArtImagePath: 'assets/images/angry/angry1.jpg',
        audioPath: 'audio/angry/angry1.mp3',
        songType: 'angry',
      ),
      Song(
        songId: 'A2',
        songName: 'Be kind',
        artistName: 'John',
        albumArtImagePath: 'assets/images/angry/angry2.jpg',
        audioPath: 'audio/angry/angry2.mp3',
        songType: 'angry',
      ),
    ],
  };

  String _currentMood = 'sad'; // default mood
  int? _currentSongIndex; // current song index

  // audio player
  final AudioPlayer _audioPlayer = AudioPlayer();

  // durations
  Duration _currentDuration = Duration.zero;
  Duration _totalDuration = Duration.zero;

  // constructor
  PlaylistProvider() {
    WidgetsBinding.instance.addObserver(this); // Add observer for app lifecycle
    listenToDuration();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      // App is in the background, stop the music
      pause();
    }
  }

  // initially not playing
  bool _isPlaying = false;

  // play the song
  void play() async {
    final String path = _playlists[_currentMood]![_currentSongIndex!].audioPath;
    await _audioPlayer.stop(); // stop current song
    await _audioPlayer.play(AssetSource(path)); // play new song
    _isPlaying = true;
    notifyListeners();
  }

  // pause current song
  void pause() async {
    await _audioPlayer.pause();
    _isPlaying = false;
    notifyListeners();
  }

  // resume playing
  void resume() async {
    await _audioPlayer.resume();
    _isPlaying = true;
    notifyListeners();
  }

  // pause or resume
  void pauseOrResume() async {
    if (_isPlaying) {
      pause();
    } else {
      resume();
    }
    notifyListeners();
  }

  // seek to a specific position in the current song
  void seek(Duration position) async {
    await _audioPlayer.seek(position);
  }

  // play next song
  void playNextSong() {
    if (_currentSongIndex == null) return;

    // Get the playlist for current mood
    final currentPlaylist = _playlists[_currentMood] ?? [];
    if (currentPlaylist.isEmpty) return;

    // Calculate next index
    final nextIndex =
        _currentSongIndex! >= currentPlaylist.length - 1
            ? 0 // Loop back to first song
            : _currentSongIndex! + 1; // Go to next song

    // Update current song index (this will trigger play())
    currentSongIndex = nextIndex;
    notifyListeners();
  }

  // play previous song
  void playPreviousSong() {
    if (_currentSongIndex == null) return;

    // Get the playlist for current mood
    final currentPlaylist = _playlists[_currentMood] ?? [];
    if (currentPlaylist.isEmpty) return;

    // Calculate previous index
    final previousIndex =
        _currentSongIndex! <= 0
            ? currentPlaylist.length -
                1 // Loop back to last song
            : _currentSongIndex! - 1; // Go to previous song

    // Update current song index (this will trigger play())
    currentSongIndex = previousIndex;
    notifyListeners();
  }

  // Listen to duration
  void listenToDuration() {
    // listen for total duration
    _audioPlayer.onDurationChanged.listen((newDuration) {
      _totalDuration = newDuration;
      notifyListeners();
    });

    // listen for current duration
    _audioPlayer.onPositionChanged.listen((newPosition) {
      _currentDuration = newPosition;
      notifyListeners();
    });

    // listen for song completion
    _audioPlayer.onPlayerComplete.listen((event) {
      playNextSong();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this); // Remove observer
    _audioPlayer.dispose(); // Dispose the audio player
    super.dispose();
  }

  List<Song> get playlist => _playlists[_currentMood] ?? [];
  String get currentMood => _currentMood;
  int? get currentSongIndex => _currentSongIndex;
  bool get isPlaying => _isPlaying;
  Duration get currentDuration => _currentDuration;
  Duration get totalDuration => _totalDuration;

  set currentSongIndex(int? newIndex) {
    // update current song index
    _currentSongIndex = newIndex;

    if (newIndex != null) {
      // play the song at the new index
      play();
    }

    // update UI
    notifyListeners();
  }

  set currentMood(String mood) {
    _currentMood = mood;
    _currentSongIndex = null; // Reset current song when mood changes
    notifyListeners();
  }
}
