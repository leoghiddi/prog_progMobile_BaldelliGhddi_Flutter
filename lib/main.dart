import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:goodgames/screens/login_screen.dart';
import 'package:goodgames/screens/main_screen.dart';  
import 'package:goodgames/services/auth_service.dart';
import 'package:goodgames/services/firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GoodGames',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.red,
        useMaterial3: true,
      ),
      home: StreamBuilder(
        stream: AuthService().userChanges,
        builder: (context, snapshot) {
          // Se c'è un utente, vai alla home altrimenti al login
          if (snapshot.hasData) {
            return const MainScreen();
          }
          return const LoginScreen();
        },
      ),
    );
  }
}