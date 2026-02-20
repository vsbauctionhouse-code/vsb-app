import 'package:Galleria/providers/counter_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/Launcher/app_launcher.dart';
import 'core/constant/app_fonts.dart';
import 'modules/Authentication/provider/auth_provider.dart';
import 'modules/splash/views/splash_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CounterProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),

      ],
      child: SafeArea(
        top: false,
        bottom: true,
        child: MaterialApp(
          title: 'Galleria',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            fontFamily: AppFonts.timesNewRoman,),
          home: AppLauncher(),
          // home: const SplashScreen(),
        ),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: AppFonts.timesNewRoman,),
      home: const SplashScreen(),
    );
  }
}
