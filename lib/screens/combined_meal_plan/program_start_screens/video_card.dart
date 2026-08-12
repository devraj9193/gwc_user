import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_customer_web/widgets/constants.dart';
import 'package:video_player/video_player.dart';
import '../../../utils/responsive_helper.dart';

class IntroVideoCard extends StatefulWidget {
  final String thumbnail;
  final String videoUrl;
  final String title;
  final String phaseName;

  const IntroVideoCard({
    Key? key,
    required this.thumbnail,
    required this.videoUrl,
    required this.title,
    required this.phaseName,
  }) : super(key: key);

  @override
  State<IntroVideoCard> createState() => _IntroVideoCardState();
}

class _IntroVideoCardState extends State<IntroVideoCard> {
  VideoPlayerController? _controller;
  bool isPlaying = false;
  String videoDuration = "";

  Future<void> _playVideo() async {
    if (_controller == null) {
      _controller = VideoPlayerController.networkUrl(
        Uri.parse(widget.videoUrl),
      );

      await _controller!.initialize();

      final duration = _controller!.value.duration;

      final minutes = duration.inMinutes;
      final seconds = duration.inSeconds % 60;

      videoDuration =
      "$minutes:${seconds.toString().padLeft(2, '0')}";
    }

    setState(() {
      isPlaying = true;
    });

    _controller!.play();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 900),
        margin: EdgeInsets.only(
            top: 2.h,
            bottom: 4.h,
            left: responsive.isDesktop ? 8.w : 0,
            right: responsive.isDesktop ? 8.w : 0),
        height: responsive.isDesktop ? 50.h : 35.h,
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.12),
                blurRadius: 25,
                offset: const Offset(0, 12),
              ),
            ],
            border: Border.all(color: gWhiteColor, width: 2)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Stack(
            alignment: Alignment.center,
            children: [
              /// 🎥 VIDEO (FADE + SCALE IN)
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 500),
                child: isPlaying && _controller != null
                    ? _controller!.value.isInitialized
                        ? TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0.95, end: 1),
                            duration: const Duration(milliseconds: 400),
                            builder: (context, scale, child) {
                              return Transform.scale(
                                scale: scale,
                                child: child,
                              );
                            },
                            child: SizedBox.expand(
                              child: FittedBox(
                                fit: BoxFit.fill,
                                child: SizedBox(
                                  width: _controller!.value.size.width,
                                  height: _controller!.value.size.height,
                                  child: VideoPlayer(_controller!),
                                ),
                              ),
                            ),
                          )
                        : const Center(child: CircularProgressIndicator())
                    : const SizedBox(),
              ),

              /// 🖼 THUMBNAIL + OVERLAY
              AnimatedOpacity(
                duration: const Duration(milliseconds: 400),
                opacity: isPlaying ? 0 : 1,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      widget.thumbnail,
                      fit: BoxFit.cover,
                    ),
                    Container(
                      color: Colors.black.withOpacity(0.4),
                    ),
                  ],
                ),
              ),

              /// ▶ CONTENT
              if (!isPlaying)
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    GestureDetector(
                      onTap: _playVideo,
                      child: AnimatedScale(
                        scale: 1,
                        duration: const Duration(milliseconds: 150),
                        child: Container(
                          height: 75,
                          width: 75,
                          decoration: BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.red.withOpacity(0.5),
                                blurRadius: 20,
                              )
                            ],
                          ),
                          child: const Icon(
                            Icons.play_arrow,
                            color: Colors.white,
                            size: 38,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      widget.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "$videoDuration • ${widget.phaseName}",
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
