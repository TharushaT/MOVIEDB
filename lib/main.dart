import 'package:flutter/material.dart';
import 'package:MOVIE_DB/home.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
   
        colorScheme: .fromSeed(seedColor: Colors.deepPurple),
      ),
      home: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: CyberHomePage(),
        theme: ThemeData.dark(),
      ),
    );
  }
}
