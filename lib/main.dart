import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/favoris_model.dart';
import 'providers/reglages_model.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => FavorisModel()..charger(),
        ),
        ChangeNotifierProvider(
          create: (_) => ReglagesModel()..charger(),
        ),
      ],
      child: const PatrimoniaApp(),
    ),
  );
}

class PatrimoniaApp extends StatelessWidget {
  const PatrimoniaApp({super.key});

  @override
  Widget build(BuildContext context) {
    const graine = Color(0xFFB5651D);

    return MaterialApp(
      title: 'Patrimonia',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: graine),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: graine,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: context.watch<ReglagesModel>().sombre
          ? ThemeMode.dark
          : ThemeMode.light,
      home: const HomeScreen(),
    );
  }
}