import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:tuespacio/core/database/local_storage.dart';
import 'package:tuespacio/core/database/app_provider.dart';
import 'package:tuespacio/core/theme/app_theme.dart';
import 'package:tuespacio/features/navigation_shell.dart';

void main() async {
  // Ensure Flutter engine bindings are initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Set status bar navigation colors to transparent/dark for immersive feel
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF0D0B18),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  // Initialize SharedPreferences databases
  await LocalStorage.init();

  runApp(const TuEspacioApp());
}

class TuEspacioApp extends StatelessWidget {
  const TuEspacioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppProvider()),
      ],
      child: MaterialApp(
        title: 'TuEspacio',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const NavigationShell(),
      ),
    );
  }
}
