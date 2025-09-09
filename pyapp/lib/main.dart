import 'package:flutter/material.dart';

import 'Database/Database.dart';
import 'Screens/home/home.dart';

void main() async {
  // تأكد من تهيئة Flutter binding
  WidgetsFlutterBinding.ensureInitialized();
  
  // قم بتهيئة قاعدة البيانات
  await DatabaseHelper().database;
  
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'حساباتي',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: HomePage(),
    );
  }
}
