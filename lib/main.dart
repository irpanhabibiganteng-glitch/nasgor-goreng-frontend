import 'package:flutter/material.dart';

import 'screens/splash_screen.dart';

void main() {
  runApp(
    MaterialApp(
      title: 'Nasi Goreng Pakde Markum',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.red),
      home: const SplashScreen(),
    ),
  );
}
