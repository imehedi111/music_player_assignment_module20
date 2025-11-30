import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'models/song_model.dart';

class MusicPlayerHome extends StatefulWidget {
  const MusicPlayerHome({super.key});

  @override
  State<MusicPlayerHome> createState() => _MusicPlayerHomeState();
}

class _MusicPlayerHomeState extends State<MusicPlayerHome> {
  //here declaring instance of audio player...///
  final AudioPlayer _audioPlayer = AudioPlayer();

  final List<SongModel> _playList = [
    SongModel(
      songName: "Sample 1",
      artiestName: "Mehedi",
      songUrl: 'https://samplelib.com/lib/preview/mp3/sample-3s.mp3',
      songDurationInSeconds: 3,
    ),
    SongModel(
      songName: "Sample 2",
      artiestName: "Hasan",
      songUrl: 'https://samplelib.com/lib/preview/mp3/sample-6s.mp3',
      songDurationInSeconds: 6,
    ),
    SongModel(
      songName: "Sample 3",
      artiestName: "Rana",
      songUrl: 'https://samplelib.com/lib/preview/mp3/sample-9s.mp3',
      songDurationInSeconds: 9,
    ),
    SongModel(
      songName: "Sample 4",
      artiestName: "Setu",
      songUrl: 'https://samplelib.com/lib/preview/mp3/sample-12s.mp3',
      songDurationInSeconds: 12,
    ),
    SongModel(
      songName: "Sample 5",
      artiestName: "Rumi",
      songUrl: 'https://samplelib.com/lib/preview/mp3/sample-15s.mp3',
      songDurationInSeconds: 19,
    ),
  ];

  int _currentIndex = 0;
  bool _isPlaying = false;

  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  @override
  void initState() {
    _listenToPlayer();
    _playSong(_currentIndex);
    super.initState();
  }

  //listener here.........//
  void _listenToPlayer() {
    _audioPlayer.onDurationChanged.listen((duration) {
      setState(() => _duration = duration);
    });

    _audioPlayer.onPositionChanged.listen((position) {
      setState(() => _position = position);
    });

    _audioPlayer.onPlayerStateChanged.listen((state) {
      setState(() => _isPlaying = state == PlayerState.playing);
    });

    _audioPlayer.onPlayerComplete.listen((_) => _next());
  }

  //song play methode......//
  Future<void> _playSong(int index) async {
    _currentIndex = index;
    final song = _playList[index];

    setState(() {
      _position = Duration.zero;
      _duration = Duration(seconds: song.songDurationInSeconds);
    });

    await _audioPlayer.stop();
    await _audioPlayer.play(UrlSource(_playList[index].songUrl));
  }

  Future<void> _next() async {
    final int next = (_currentIndex + 1) % _playList.length;
    await _playSong(next);
  }

  Future<void> _previous() async {
    final int previous =
        (_currentIndex - 1 + _playList.length) % _playList.length;
    await _playSong(previous);
  }

  //toggle button for play song....//
  Future<void> _togglePlayButton() async {
    if (_isPlaying) {
      await _audioPlayer.pause();
    } else {
      await _audioPlayer.resume();
    }
  }

  String _formatDuration(Duration duration) {
    final int minutes = duration.inMinutes;
    final int seconds = duration.inSeconds.remainder(60);
    return "$minutes : ${seconds.toString().padLeft(2, "0")}";
  }

  @override
  Widget build(BuildContext context) {
    final SongModel song = _playList[_currentIndex];
    final double maxSecond = max(_duration.inSeconds.toDouble(), 1);
    final double currentSecond = _position.inSeconds.toDouble().clamp(
      0,
      maxSecond,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'MH Music Player',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.white,
            fontSize: 30,
          ),
        ),
        backgroundColor: Colors.teal,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          children: [
            Card(
              elevation: 5,
              borderOnForeground: true,
              surfaceTintColor: Colors.teal,
              shadowColor: Colors.grey,
              child: Padding(
                padding: const EdgeInsets.only(
                  bottom: 50,
                  top: 50,
                  left: 20,
                  right: 20,
                ),
                child: Column(
                  children: [
                    Text(
                      song.songName,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w500,
                        color: Colors.teal,
                      ),
                    ),
                    Text(song.artiestName),
                    Slider(
                      inactiveColor: Colors.grey.shade400,
                      thumbColor: Colors.teal,
                      activeColor: Colors.teal,
                      value: currentSecond,
                      min: 0,
                      max: maxSecond,
                      onChanged: (value) async {
                        final position = Duration(seconds: value.toInt());
                        await _audioPlayer.seek(position);
                      },
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(_formatDuration(_position)),
                        Text(_formatDuration(_duration)),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        IconButton(
                          onPressed: _previous,
                          icon: Icon(Icons.skip_previous, color: Colors.teal,),
                        ),
                        IconButton(
                          onPressed: _togglePlayButton,
                          icon: Icon(
                            _isPlaying ? Icons.pause : Icons.play_circle, color: Colors.teal,
                          ),
                        ),
                        IconButton(
                          onPressed: _next,
                          icon: Icon(Icons.skip_next, color: Colors.teal,),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 7),
            Text(
              'Song List',
              style: TextStyle(
                fontSize: 22,
                color: Colors.teal,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.start,
            ),
            SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                itemCount: _playList.length,
                itemBuilder: (context, index) {
                  final SongModel song = _playList[index];
                  final bool isCurrent = index == _currentIndex;
                  return ListTile(
                    title: Text(song.songName),
                    subtitle: Text(song.artiestName),
                    trailing: Icon(
                      isCurrent && _isPlaying ? Icons.pause : Icons.play_arrow, color: Colors.teal,
                    ),
                    leading: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        isCurrent && _isPlaying
                            ? CircleAvatar(
                                child: Icon(
                                  Icons.queue_music_rounded,
                                  color: Colors.white,
                                ),
                                backgroundColor: Colors.teal,
                              )
                            : CircleAvatar(
                                backgroundColor: Colors.grey.shade300,
                                child: Text(
                                  '${index + 1}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 18,
                                  ),
                                ),
                              ),
                      ],
                    ),
                    onTap: () => _playSong(index),
                    selected: isCurrent,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
