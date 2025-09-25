import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

void main() {
  runApp(const FormationApp());
}

class FormationApp extends StatelessWidget {
  const FormationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Formations',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  final List<Map<String, String>> videos = const [
    {"title": "1. Consulter les taches à réaliser", "path": "assets/videos/1. Consulter les taches à réaliser.mp4"},
    {"title": "2. Réception des affiches", "path": "assets/videos/2. Réception des affiches.mp4"},
    {"title": "3. Emplacements à afficher", "path": "assets/videos/3. Emplacements à afficher.mp4"},
    {"title": "4. Valider la pose de l'affiche- Option recherche", "path": "assets/videos/4. Valider la pose de l'affiche- Option recherche.mp4"},
    {"title": "5. Déclaration d'une anomalie", "path": "assets/videos/5. Déclaration d'une anomalie.mp4"},
    {"title": "6. Récap tâches", "path": "assets/videos/6. Récap tâches.mp4"},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Formations')),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: videos.map((video) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 24.0),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => VideoPlayerScreen(video['title']!, video['path']!),
                        ),
                      );
                    },
                    child: Text(video['title']!, style: const TextStyle(fontSize: 16)),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class VideoPlayerScreen extends StatefulWidget {
  final String title;
  final String videoPath;
  const VideoPlayerScreen(this.title, this.videoPath, {super.key});

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  late VideoPlayerController _controller;
  bool _isInitializing = true;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.asset(widget.videoPath)
      ..initialize().then((_) {
        setState(() {
          _isInitializing = false;
        });
        _controller.play();
      }).catchError((error) {
        // Si erreur (ex : asset manquant), on affiche snackbar
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erreur lecture vidéo : $error')),
          );
        }
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildPlayer() {
    if (_isInitializing) {
      return const Center(child: CircularProgressIndicator());
    }
    if (!_controller.value.isInitialized) {
      return const Center(child: Text('Impossible d\'initialiser la vidéo'));
    }
    return AspectRatio(
      aspectRatio: _controller.value.aspectRatio,
      child: VideoPlayer(_controller),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
      ),
      body: Center(child: _buildPlayer()),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          setState(() {
            _controller.value.isPlaying ? _controller.pause() : _controller.play();
          });
        },
        child: Icon(_controller.value.isPlaying ? Icons.pause : Icons.play_arrow),
      ),
    );
  }
}
