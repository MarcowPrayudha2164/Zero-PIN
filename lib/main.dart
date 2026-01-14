import 'package:flutter/material.dart';
import 'package:zero_pin/components/color.dart';
import 'package:zero_pin/components/routes.dart';
import 'package:zero_pin/screens/splash_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        fontFamily: 'Montserrat',
        scaffoldBackgroundColor: backgroundColor,
      ),
      routes: appRoutes,
      debugShowCheckedModeBanner: false,
      initialRoute: SplashScreen.routes,
    );
  }
}
