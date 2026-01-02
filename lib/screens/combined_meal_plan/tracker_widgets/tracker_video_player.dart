import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';

class TrackerVideoPlayer extends StatefulWidget {
  final String url;
  const TrackerVideoPlayer({Key? key, required this.url}) : super(key: key);

  @override
  State<TrackerVideoPlayer> createState() => _TrackerVideoPlayerState();
}

class _TrackerVideoPlayerState extends State<TrackerVideoPlayer> {
  late VideoPlayerController _videoPlayerController;
  late ChewieController _chewieController;

  @override
  void initState() {
    super.initState();
    _videoPlayerController = VideoPlayerController.network(
      widget.url,
    )..initialize().then((_) {
        setState(() {}); // Update UI when the video is ready
      });
    _chewieController = ChewieController(
      videoPlayerController: _videoPlayerController,
      autoPlay: true,
      looping: true,
    );
  }

  @override
  void dispose() {
    _videoPlayerController.dispose();
    _chewieController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.close, color: Colors.white, size: 30),
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
            ),
            if (_videoPlayerController.value.isInitialized)
              AspectRatio(
                aspectRatio: _videoPlayerController.value.aspectRatio,
                child: Chewie(controller: _chewieController),
              )
            else
              const CircularProgressIndicator(), // Show loader while video initializes
          ],
        ),
      ],
    );
  }
}
