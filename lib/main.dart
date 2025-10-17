import 'package:flutter/material.dart';
import 'pages/login_page.dart';

void main() {
  runApp(const PhoneBookApp());
}

class PhoneBookApp extends StatelessWidget {
  const PhoneBookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Phonebook App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: Colors.grey[50], // สีพื้นหลังแอป
        fontFamily: 'Roboto', // (ถ้าต้องการใช้ฟอนต์อื่น)
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
      home: const LoginPage(),
    );
  }
}