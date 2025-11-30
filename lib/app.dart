import 'package:flutter/material.dart';
import 'package:mymusicapp/music_player_home.dart';
class MyMusicApp extends StatelessWidget {
  const MyMusicApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: MusicPlayerHome(),
    );
  }
}