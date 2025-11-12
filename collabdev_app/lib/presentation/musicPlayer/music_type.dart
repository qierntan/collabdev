import 'package:flutter/material.dart';
import 'playlist_page.dart';
import '../../component/bottom_navigation.dart';
import 'package:flutter_translate/flutter_translate.dart';
import '../home_page.dart';

class MusicType extends StatefulWidget {
  const MusicType({super.key});

  @override
  State<MusicType> createState() => _MusicTypeState();
}

class _MusicTypeState extends State<MusicType> {
  final List<String> allMoods = ['happy', 'sad', 'angry'];

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // Prevent default back navigation
      onPopInvoked: (bool didPop) async {
        if (!didPop) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => HomePage()),
          );
        }
        return; // Prevent default back navigation
      },
      child: Scaffold(
        backgroundColor: Colors.grey[100],
        body: SafeArea(
          child: Stack(
            children: [
              // Background Image
              Positioned.fill(
                child: FittedBox(
                  fit: BoxFit.cover,
                  child: Image.asset(
                    'assets/images/backgroundImage.jpg', // Replace with your image path
                  ),
                ),
              ),
              // Content
              Column(
                mainAxisSize: MainAxisSize.min, // Center the content vertically
                crossAxisAlignment:
                    CrossAxisAlignment.center, // Align content horizontally
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 20,
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft, // Align text to the left
                      child: Text(
                        translate('music.choose_playlist'),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color.fromARGB(221, 255, 255, 255),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Display three fixed music types
                  Center(
                    child: Column(
                      children: [
                        _buildMoodCard('happy'),
                        _buildMoodCard('sad'),
                        _buildMoodCard('angry'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        bottomNavigationBar: const BottomNavigation(currentIndex: 2),
      ),
    );
  }

  Widget _buildMoodCard(String mood) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => PlaylistPage(mood: mood)),
        );
      },
      child: Container(
        width: 160,
        height: 160,
        margin: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_getMoodColor(mood), _getMoodColor(mood).withOpacity(0.7)],
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: _getMoodColor(mood).withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Background Pattern
            Positioned(
              right: -20,
              bottom: -20,
              child: Icon(
                _getMoodIcon(mood),
                size: 100,
                color: Colors.white.withOpacity(0.2),
              ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(_getMoodIcon(mood), size: 35, color: Colors.white),
                      const SizedBox(height: 12),
                      Text(
                        translate('music.${mood.toUpperCase()}'),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getMoodColor(String mood) {
    switch (mood.toLowerCase()) {
      case 'happy':
        return Colors.amber;
      case 'sad':
        return Colors.blue;
      case 'angry': // Updated color for "angry"
        return Colors.red; // Changed to red to reflect anger
      default:
        return Colors.indigo;
    }
  }

  IconData _getMoodIcon(String mood) {
    switch (mood) {
      case 'happy':
        return Icons.sentiment_very_satisfied; // Smiling face for happy
      case 'sad':
        return Icons.sentiment_dissatisfied; // Sad face for sad
      case 'angry':
        return Icons
            .sentiment_very_dissatisfied; // Very dissatisfied face for angry
      default:
        return Icons.music_note; // Default music note icon
    }
  }
}
