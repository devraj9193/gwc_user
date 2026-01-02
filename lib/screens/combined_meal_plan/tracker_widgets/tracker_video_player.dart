import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';

class TrackerVideoPlayer extends StatefulWidget {
  final String url;

  const TrackerVideoPlayer({Key? key, required this.url}) : super(key: key);

  @override
  State<TrackerVideoPlayer> createState() => _TrackerVideoPlayerState();
}

class _TrackerVideoPlayerState extends State<TrackerVideoPlayer> {
  VideoPlayerController? _videoPlayerController;
  ChewieController? _chewieController;

  @override
  void initState() {
    super.initState();
    _videoPlayerController = VideoPlayerController.network(
      widget.url,
    );

    _chewieController = ChewieController(
      videoPlayerController: _videoPlayerController!,
      aspectRatio: 16 / 9, // Adjust aspect ratio according to the video
      autoPlay: true,
      looping: false,
      allowFullScreen: true, // Enables fullscreen mode
      fullScreenByDefault: false, // Fullscreen not enabled by default
      deviceOrientationsAfterFullScreen: [
        DeviceOrientation.portraitUp,
      ],
      deviceOrientationsOnEnterFullScreen: [
        DeviceOrientation.landscapeRight,
        DeviceOrientation.landscapeLeft,
      ],
    );
  }

  @override
  void dispose() {
    _videoPlayerController?.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // if (!_videoPlayerController.value.isInitialized || _chewieController == null) {
    //   return const Center(child: CircularProgressIndicator());
    // }

    return Center(
      child: Chewie(
        controller: _chewieController!,
      ),
    );
  }
}
