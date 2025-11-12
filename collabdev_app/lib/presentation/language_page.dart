import 'package:flutter/material.dart';
import 'package:flutter_translate/flutter_translate.dart';
import '../component/bottom_navigation.dart';
import 'home_page.dart';
import '../utils/responsive_size.dart';

class LanguagePage extends StatefulWidget {
  const LanguagePage({super.key});

  @override
  State<LanguagePage> createState() => _LanguagePageState();
}

class _LanguagePageState extends State<LanguagePage> {
  String? _selectedLocale;

  @override
  void initState() {
    super.initState();
    final currentLocale = LocalizedApp.of(context).delegate.currentLocale;
    _selectedLocale =
        currentLocale.toString().startsWith('en')
            ? 'en_US'
            : currentLocale.languageCode;
  }

  void _selectLanguage(String locale) {
    setState(() {
      _selectedLocale = locale;
    });
  }

  void _confirmSelection() {
    if (_selectedLocale != null) {
      changeLocale(context, _selectedLocale!);

      Future.delayed(const Duration(milliseconds: 100), () {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => HomePage()),
          (route) => false,
        );
      });
    }
  }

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
        return Future.value(false); // Prevent default back navigation
      },
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          automaticallyImplyLeading: false,
        ),
        body: Stack(
          children: [
            // Background Image
            Positioned.fill(
              child: Image.asset(
                'assets/images/backgroundImage.jpg',
                fit: BoxFit.cover,
              ),
            ),
            // Content
            Center(
              child: Container(
                width: ResponsiveSize.getProportionateScreenWidth(320),
                padding: EdgeInsets.symmetric(
                  vertical: ResponsiveSize.getProportionateScreenHeight(16),
                  horizontal: ResponsiveSize.getProportionateScreenWidth(16),
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      translate('language.selection.title'),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildLanguageButton('English', 'en_US', '🇺🇸'),
                    _buildLanguageButton('Bahasa Melayu', 'ms', '🇲🇾'),
                    _buildLanguageButton('日本語', 'ja', '🇯🇵'),
                    _buildLanguageButton('한국어', 'ko', '🇰🇷'),
                    _buildLanguageButton('ไทย', 'th', '🇹🇭'),
                    _buildLanguageButton('中文', 'zh', '🇨🇳'),
                    SizedBox(
                      height: ResponsiveSize.getProportionateScreenHeight(20),
                    ),
                    ElevatedButton(
                      onPressed: _confirmSelection,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue[700],
                        foregroundColor: Colors.white,
                        minimumSize: Size(
                          ResponsiveSize.getProportionateScreenWidth(200),
                          ResponsiveSize.minTapSize,
                        ),
                        padding: EdgeInsets.symmetric(
                          vertical: ResponsiveSize.getProportionateScreenHeight(
                            12,
                          ),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        translate('button.confirm'),
                        style: TextStyle(
                          fontSize: ResponsiveSize.getProportionateScreenWidth(
                            16,
                          ),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: const BottomNavigation(currentIndex: 1),
      ),
    );
  }

  Widget _buildLanguageButton(String label, String locale, String flag) {
    final isSelected =
        locale == 'en_US'
            ? _selectedLocale?.startsWith('en') ?? false
            : _selectedLocale == locale;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: ElevatedButton(
        onPressed: () => _selectLanguage(locale),
        style: ElevatedButton.styleFrom(
          backgroundColor:
              isSelected ? Colors.blue.withOpacity(0.1) : Colors.white,
          foregroundColor: Colors.blue[700],
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side:
                isSelected
                    ? BorderSide(color: Colors.blue[700]!, width: 2)
                    : BorderSide.none,
          ),
          elevation: 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text(flag, style: const TextStyle(fontSize: 24)),
                const SizedBox(width: 12),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            if (isSelected)
              Icon(Icons.check_circle, color: Colors.blue[700], size: 24),
          ],
        ),
      ),
    );
  }
}
