import 'package:flutter/material.dart';
import 'package:zero_pin/screens/home_screen.dart';
import 'package:zero_pin/screens/splash_screen.dart';

final Map<String, WidgetBuilder> appRoutes = {
  SplashScreen.routes: (context) => const SplashScreen(),
  HomeScreen.routes: (context) => const HomeScreen(),
};