import 'package:flutter/material.dart';
import 'package:flutter_application_2/diohelper.dart';
import 'package:flutter_application_2/loginPage.dart';


void main() {
  DioHelper.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: LoginPage(),
      
    );
  }
}


