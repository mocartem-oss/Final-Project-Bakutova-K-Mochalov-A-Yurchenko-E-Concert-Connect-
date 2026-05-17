import 'package:flutter/material.dart';
import 'auth_screen.dart';
import 'home_screen.dart';
import 'messages_screen.dart';
import 'chat_screen.dart';
import 'profile_screen.dart';


void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Concert Connect',
      debugShowCheckedModeBanner: false,

      // стартовый экран
      home: AuthScreen(),

      // маршруты
      routes: {
        '/home': (context) => HomeScreen(),
        '/messages': (context) => MessagesScreen(),
        '/chat': (context) => ChatScreen(),
        '/profile': (context) => ProfileScreen(),
},
    );
  }
}