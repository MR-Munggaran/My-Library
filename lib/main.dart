import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:library_mobile/provider/author_provider.dart';
import 'package:library_mobile/provider/book_provider.dart';
import 'package:library_mobile/provider/category_provider.dart';
import 'package:library_mobile/screen/splash_screen.dart';
import 'package:library_mobile/style/theme/library_theme.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => BookProvider()),
        ChangeNotifierProvider(create: (_) => CategoryProvider()),
        ChangeNotifierProvider(create: (_) => AuthorProvider()),   
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Manajemen Buku',
      theme: LibraryTheme.lightTheme,
      darkTheme: LibraryTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: SplashScreen(),
    );
  }
}
