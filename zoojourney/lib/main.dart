import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:zoojourney/firebase_options.dart';
import 'package:zoojourney/screens/favorite_screen.dart';
import 'package:zoojourney/screens/main_screen.dart';
import 'package:zoojourney/screens/second_screen.dart';
import 'package:zoojourney/screens/sign_in_screen.dart';
import 'package:zoojourney/screens/sign_up_screen.dart';
import 'package:zoojourney/screens/first_screen.dart';

// 1. Buat variabel global untuk mengontrol tema
final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // 2.Ambil data tema yang tersimpan di SharedPreferences saat aplikasi pertama dibuka
  final prefs = await SharedPreferences.getInstance();
  final isDark = prefs.getBool('isDark') ?? false;

  // set tema awal sesuai data yang tersimpan
  themeNotifier.value = isDark ? ThemeMode.dark : ThemeMode.light;

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    // 3. Bungkus MaterialApp dengan ValueListenableBuilder
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (_, ThemeMode currentMode, __) {
        return MaterialApp(
          title: 'App ZooJourney',
          // Tema Terang
          theme: ThemeData(
            brightness: Brightness.light,
            primarySwatch: Colors.green,
            scaffoldBackgroundColor: Colors.white,
            // Bagian Appbar
            appBarTheme: AppBarTheme(
              backgroundColor: Colors.green.shade600, 
              foregroundColor: Colors.white,
            ),
            // Bagian Navbar
            bottomNavigationBarTheme: BottomNavigationBarThemeData(
              backgroundColor: Colors.white,
              selectedItemColor: Colors.grey.shade600,
              unselectedItemColor: Colors.grey
            )
          ),

          // Tema hitam (dark Mode)
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            primarySwatch: Colors.green,
            scaffoldBackgroundColor: Colors.black,
            // bagiam APpbar
            appBarTheme: AppBarTheme(
              backgroundColor: Colors.grey.shade900,
              foregroundColor: Colors.white,
            ),
            // bagian Navbar
            bottomNavigationBarTheme: BottomNavigationBarThemeData(
              backgroundColor: Colors.grey.shade900,
              selectedItemColor: Colors.greenAccent,
              unselectedItemColor: Colors.grey.shade600,
            )
          ),
          // Tema sedang aktif
          themeMode: currentMode,

          debugShowCheckedModeBanner: false,
          // title: 'Flutter Demo',
          // theme: ThemeData(
          //   colorScheme: .fromSeed(seedColor: Colors.deepPurple),
          // ),
          // home: SigninScreen(),
          initialRoute: '/',
          routes: {
            '/': (context) => const FirstScreen(),
            '/secondScreen': (context) => const SecondScreen(),
            '/mainScreen': (context) => const MainScreen(),
            '/favoritScreen': (context) => const FavoriteScreen(),
            '/signIn': (context) => const SigninScreen(),
            '/signUp': (context) => const SignupScreen(),
          },
        );
      },
    );
  }
}
