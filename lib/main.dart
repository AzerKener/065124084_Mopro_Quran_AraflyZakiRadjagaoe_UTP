import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'providers/bookmark_provider.dart';
import 'providers/last_read_provider.dart';
import 'providers/quran_provider.dart';
import 'providers/settings_provider.dart';
import 'screens/main_shell.dart';
import 'services/local_storage_service.dart';
import 'services/quran_api_service.dart';
import 'utils/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ),
  );
  await initializeDateFormatting('id_ID');
  final storage = await LocalStorageService.create();
  runApp(NurQuranApp(storage: storage));
}

class NurQuranApp extends StatelessWidget {
  const NurQuranApp({super.key, required this.storage});

  final LocalStorageService storage;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<LocalStorageService>.value(value: storage),
        Provider<QuranApiService>(
          create: (_) => QuranApiService(),
          dispose: (_, api) => api.dispose(),
        ),
        ChangeNotifierProvider<SettingsProvider>(
          create: (_) => SettingsProvider(storage),
        ),
        ChangeNotifierProvider<BookmarkProvider>(
          create: (_) => BookmarkProvider(storage),
        ),
        ChangeNotifierProvider<LastReadProvider>(
          create: (_) => LastReadProvider(storage),
        ),
        ChangeNotifierProvider<QuranProvider>(
          create: (context) => QuranProvider(
            context.read<QuranApiService>(),
            storage,
          ),
        ),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settingsProvider, _) {
          return MaterialApp(
            title: 'Nur Quran',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: settingsProvider.settings.themeMode,
            locale: const Locale('id', 'ID'),
            supportedLocales: const [Locale('id', 'ID'), Locale('en')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: const MainShell(),
          );
        },
      ),
    );
  }
}
