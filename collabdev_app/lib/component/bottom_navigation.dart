import 'package:collabdev_app/model/profile_provider.dart';
import 'package:collabdev_app/services/ai/gemini_service.dart';
import 'package:flutter/material.dart';
import 'package:collabdev_app/presentation/home_page.dart';
import '../presentation/musicPlayer/music_type.dart';
import '../presentation/language_page.dart';
import 'package:flutter_translate/flutter_translate.dart';
import '../presentation/profile_page.dart';
import '../presentation/reward_page.dart';

class BottomNavigation extends StatefulWidget {
  final int? currentIndex;
  const BottomNavigation({super.key, this.currentIndex});

  @override
  State<BottomNavigation> createState() => _BottomNavigationState();
}

class _BottomNavigationState extends State<BottomNavigation> {
  String? _profileImageUrl; // Store the fetched profile image URL

  @override
  void initState() {
    super.initState();
    _fetchProfileImage(); // Fetch the profile image on initialization
  }

  Future<void> _fetchProfileImage() async {
    try {
      final profileImageUrl = await ProfileProvider().fetchProfileImage();
      if (mounted) {
        setState(() {
          _profileImageUrl = profileImageUrl;
        });
      }
    } catch (e) {
      if (mounted) {
        try {
          final currentLocale =
              LocalizedApp.of(context).delegate.currentLocale.languageCode;

          final translatedError = await MessageApiService().translateMessage(
            e.toString(),
            currentLocale,
          );

          if (mounted) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(translatedError)));
          }
        } catch (translationError) {
          if (mounted) {
            final currentLocale =
                LocalizedApp.of(context).delegate.currentLocale.languageCode;

            final translatedError = await MessageApiService().translateMessage(
              e.toString(),
              currentLocale,
            );

            if (mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(translatedError)));
            }
          }
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Ensure index is valid (0 to 4)
    final validIndex =
        widget.currentIndex == -1 ? 0 : (widget.currentIndex ?? 0);

    return Container(
      color: Colors.white,
      child: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: translate('nav.home'),
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.language),
            label: translate('nav.translate'),
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.music_note_rounded),
            label: translate('nav.music'),
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.redeem),
            label: translate('nav.redeem'),
          ),
          BottomNavigationBarItem(
            icon:
                _profileImageUrl != null
                    ? CircleAvatar(
                      radius: 12,
                      backgroundImage: NetworkImage(_profileImageUrl!),
                    )
                    : Icon(
                      Icons.person,
                    ), // Default icon if no profile for current user
            label: translate('nav.profile'),
          ),
        ],
        selectedItemColor:
            widget.currentIndex == -1 ? Colors.grey.shade800 : Colors.indigo,
        unselectedItemColor: Colors.grey.shade800,
        currentIndex: validIndex,
        onTap: (index) {
          if (index == widget.currentIndex) {
            // Do nothing if the tapped index is the current index
            return;
          }

          switch (index) {
            case 0:
              // Home tab
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const HomePage()),
              );
              break;
            case 1: // Translate tab
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const LanguagePage()),
              );

              break;
            case 2: // Music tab
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const MusicType()),
              );
              break;
            case 3: // Redeem tab
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const RewardPage()),
              );
              break;
            case 4: // Profile tab
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfilePage()),
              );
              break;
          }
        },
      ),
    );
  }
}
