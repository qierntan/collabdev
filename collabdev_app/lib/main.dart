import 'package:collabdev_app/entity/bottle.dart';
import 'package:collabdev_app/model/backgroundmusic_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'presentation/gate.dart';
import 'model/playlist_provider.dart';
import 'package:flutter_translate/flutter_translate.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'utils/responsive_size.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final delegate = await LocalizationDelegate.create(
    fallbackLocale: 'en_US',
    supportedLocales: ['en_US', 'ms', 'ja', 'ko', 'th', 'zh'],
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => Bottle()),
        ChangeNotifierProvider(create: (context) => PlaylistProvider()),
      ],
      child: LocalizedApp(delegate, const MyApp()),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return LocalizationProvider(
      state: LocalizationProvider.of(context).state,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
          LocalizedApp.of(context).delegate,
        ],
        supportedLocales: [
          const Locale('en', 'US'),
          const Locale('ja'),
          const Locale('ko'),
          const Locale('th'),
          const Locale('zh'),
          const Locale('ms'),
        ],
        locale: LocalizedApp.of(context).delegate.currentLocale,
        theme: ThemeData(primarySwatch: Colors.blue),
        builder: (context, child) {
          // Initialize responsive sizing
          ResponsiveSize().init(context);
          return Stack(children: [child!, const BackgroundMusicProvider()]);
        },
        home: GatePage(),
      ),
    );
  }
}
