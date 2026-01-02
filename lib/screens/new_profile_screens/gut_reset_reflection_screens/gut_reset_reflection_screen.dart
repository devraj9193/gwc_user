import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:video_player/video_player.dart';

import 'package:gwc_customer_web/screens/new_profile_screens/gut_reset_reflection_screens/widgets/group_divider.dart';
import 'package:gwc_customer_web/utils/app_config.dart';
import 'package:gwc_customer_web/widgets/widgets.dart';
import '../../../model/dashboard_model/get_dashboard_data_model.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/constants.dart';
import '../../../widgets/pdf_view.dart';
import '../../combined_meal_plan/meal_plan_portrait_video.dart';

class GutResetReflection extends StatefulWidget {
  final GetPPCPluckCards? getPPCPluckCards;
  const GutResetReflection({Key? key, this.getPPCPluckCards}) : super(key: key);

  @override
  State<GutResetReflection> createState() => _GutResetReflectionState();
}

class _GutResetReflectionState extends State<GutResetReflection> {
  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    final pluckCards = widget.getPPCPluckCards;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            /// Fixed Heading
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
              child: buildAppBar(
                () {
                  Navigator.pop(context);
                },
                showLogo: false,
                showChild: true,
                child: Text(
                  "The Gut Reset Reflection",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: kFontBold,
                    color: gBlackColor,
                    fontSize: 16.dp,
                  ),
                ),
              ),
            ),

            /// Scrollable Content
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Padding(
                      padding:
                          EdgeInsets.only(bottom: 2.h, left: 3.w, right: 3.w),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          responsive.isMobile
                              ? "assets/images/gut_reset_reflection/Banner_mobile.png"
                              : "assets/images/gut_reset_reflection/Banner_web.png",
                          height: responsive.isMobile ? 25.h : 35.h,
                          width: 100.w,
                          fit: BoxFit.fill,
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(
                          horizontal: responsive.isMobile ? 3.w : 30.w),
                      child: Card(
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 1.w,vertical: 0.5.h),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.asset(
                                  "assets/images/gut_reset_reflection/pdf_thumbnail.png",
                                  width: 50,
                                  height: 50,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              SizedBox(width: 2.w),
                              Expanded(
                                child: Text(
                                  "Gut Elemental Code",
                                  style: TextStyle(
                                    fontSize: fontSize15,
                                    fontFamily: fontMedium,
                                    color: gBlackColor,
                                  ),
                                ),
                              ),
                              SizedBox(width: 2.w),
                              ElevatedButton.icon(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ReportsPdfViewScreen(
                                        pdfUrl:
                                            pluckCards?.pluckCardPdfUrl ?? '',
                                        title: "Gut Elemental Code",
                                        videoType: "GRR-pdf",
                                      ),
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  foregroundColor: Colors.white,
                                  elevation: 2,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 8),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                icon: Icon(
                                  Icons.picture_as_pdf,
                                  size: 2.h,
                                  color: gWhiteColor,
                                ),
                                label: Text(
                                  "View",
                                  style: TextStyle(
                                    fontSize: fontSize13,
                                    fontFamily: fontMedium,
                                    color: gWhiteColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const CustomGroupDivider(),
                    Padding(
                      padding: EdgeInsets.symmetric(
                          horizontal: responsive.isMobile ? 3.w : 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Gut Elemental Code",
                            style: TextStyle(
                              fontSize: fontSize15,
                              fontFamily: fontMedium,
                              color: gBlackColor,
                            ),
                          ),
                          SizedBox(height: 1.h),
                          Wrap(
                            spacing: 20,
                            runSpacing: 5,
                            children: (pluckCards?.parts ?? [])
                                .where((part) =>
                                    part.thumbnailUrl != null &&
                                    part.videoUrl != null)
                                .map((part) {
                              return SizedBox(
                                width: responsive.isMobile
                                    ? double.infinity
                                    : MediaQuery.of(context).size.width / 4 -
                                        24,
                                child: _VideoTileWithDuration(
                                  thumbnail: part.thumbnailUrl!,
                                  title: part.title ?? "Untitled Part",
                                  views: part.description ?? "",
                                  videoUrl: part.videoUrl!,
                                  part: part.part.toString(),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 2.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VideoTileWithDuration extends StatefulWidget {
  final String thumbnail;
  final String title;
  final String views;
  final String videoUrl;
  final String part;

  const _VideoTileWithDuration({
    Key? key,
    required this.thumbnail,
    required this.title,
    required this.views,
    required this.videoUrl, required this.part,
  }) : super(key: key);

  @override
  State<_VideoTileWithDuration> createState() => _VideoTileWithDurationState();
}

class _VideoTileWithDurationState extends State<_VideoTileWithDuration> {
  String _duration = "00:00";
  late VideoPlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl));
    _controller.initialize().then((_) {
      final d = _controller.value.duration;
      setState(() {
        _duration = _formatDuration(d);
      });
    });
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    final hours = d.inHours;
    final minutes = twoDigits(d.inMinutes.remainder(60));
    final seconds = twoDigits(d.inSeconds.remainder(60));
    if (hours > 0) {
      return "$hours:$minutes:$seconds";
    } else {
      return "$minutes:$seconds";
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return VideoTile(
      thumbnail: widget.thumbnail,
      duration: _duration,
      title: widget.title,
      views: widget.views,
      videoUrl: widget.videoUrl,
      part: widget.part,
    );
  }
}


class VideoTile extends StatelessWidget {
  final String thumbnail;
  final String? duration;
  final String? title;
  final String? views;
  final String? videoUrl;
  final String? part;

  const VideoTile({
    Key? key,
    required this.thumbnail,
    this.duration,
    this.title,
    this.views,
    this.videoUrl, this.part,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return Padding(
      padding: EdgeInsets.only(bottom: responsive.isMobile ? 2.h : 1.h),
      child: responsive.isMobile
          ? _buildMobileLayout(context) // Row Layout
          : _buildWebLayout(context), // Column Layout
    );
  }

  /// Mobile Layout: Row (thumbnail left, text right)
  Widget _buildMobileLayout(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildThumbnail(context, height: 15.h, width: 40.w),
        SizedBox(width: 2.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (title != "null" && title!.isNotEmpty)
                Text(
                  title!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: gBlackColor,
                    fontSize: fontSize13,
                    fontFamily: fontBook,
                  ),
                ),
              if (title != "null" && title!.isNotEmpty) SizedBox(height: 1.h),
              if (views != "null" && views!.isNotEmpty)
                Text(
                  views!,
                  style: TextStyle(
                    color: gHintTextColor,
                    fontSize: fontSize12,
                    fontFamily: fontBook,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  /// Web/Desktop Layout: Column (title & desc above, thumbnail below)
  Widget _buildWebLayout(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildThumbnail(context, height: 23.h, width: 25.w),
        SizedBox(height: 1.h),
        if (title != "null" && title!.isNotEmpty)
          Text(
            title!,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: gBlackColor,
              fontSize: fontSize15,
              fontFamily: fontMedium,
            ),
          ),
        if (title != "null" && title!.isNotEmpty) SizedBox(height: 0.5.h),
        if (views != "null" && views!.isNotEmpty)
          Text(
            views!,
            style: TextStyle(
              color: gHintTextColor,
              fontSize: fontSize13,
              fontFamily: fontBook,
            ),
          ),
      ],
    );
  }

  /// Common thumbnail widget with play button + duration
  Widget _buildThumbnail(BuildContext context,
      {required double height, required double width}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        children: [
          // ✅ Network image with placeholder + error image
          Image.network(
            thumbnail,
            height: height,
            width: width,
            fit: BoxFit.fill,
            errorBuilder: (context, error, stackTrace) {
              return Image.asset(
                "assets/images/gut_reset_reflection/video_thumbnail_1.png",
                height: height,
                width: width,
                fit: BoxFit.fill,
              );
            },
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Container(
                height: height,
                width: width,
                color: Colors.grey.shade200,
                child: Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    value: loadingProgress.expectedTotalBytes != null
                        ? loadingProgress.cumulativeBytesLoaded /
                            loadingProgress.expectedTotalBytes!
                        : null,
                  ),
                ),
              );
            },
          ),

          // ✅ Play button overlay
          Positioned.fill(
            child: Center(
              child: IconButton(
                onPressed: () {
                  if (videoUrl == "null" || videoUrl!.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      AppConfig().showSnackbar(context, "Video not available",isError: true),
                    );
                  } else {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (ctx) => MealPlanPortraitVideo(
                          videoUrl: videoUrl ?? '',
                          heading: title ?? "",
                          videoType: "grr_part$part",
                        ),
                      ),
                    );
                  }
                },
                icon: Icon(
                  Icons.play_circle_outline_sharp,
                  color: gWhiteColor,
                  size: 4.h,
                ),
              ),
            ),
          ),

          // ✅ Duration tag (only if not empty)
          if (duration != null && duration!.isNotEmpty)
            Positioned(
              bottom: 6,
              right: 6,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: gBlackColor,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  duration!,
                  style: TextStyle(
                    color: gWhiteColor,
                    fontSize: fontSize12,
                    fontFamily: fontBook,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// class VideoTile extends StatelessWidget {
//   final String thumbnail;
//   final String duration;
//   final String title;
//   final String views;
//
//   const VideoTile({
//     Key? key,
//     required this.thumbnail,
//     required this.duration,
//     required this.title,
//     required this.views,
//   }) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);
//     return Padding(
//       padding: EdgeInsets.only(bottom: 2.h),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           ClipRRect(
//             borderRadius: BorderRadius.circular(12),
//             child: Stack(
//               children: [
//                 Image.asset(
//                   thumbnail,
//                   height: 15.h,width: 40.w,
//                   fit: BoxFit.fill,
//                 ),
//                 Positioned(
//                   left: 0,
//                   right: 0,
//                   bottom: 0,
//                   top: 0,
//                   child: IconButton(
//                     onPressed: () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(
//                           builder: (ctx) => MealPlanPortraitVideo(
//                             videoUrl:
//                                 'https://gutandhealth.com/storage/uploads/users/yoga_videos/Yoga_for_Lax_Les.mp4',
//                             heading: title,
//                           ),
//                         ),
//                       );
//                     },
//                     icon: Icon(
//                       Icons.play_circle_outline_sharp,
//                       color: gWhiteColor,
//                       size: 4.h,
//                     ),
//                   ),
//                 ),
//                 Positioned(
//                   bottom: 6,
//                   right: 6,
//                   child: Container(
//                     padding: const EdgeInsets.all(4),
//                     decoration: BoxDecoration(
//                         color: gBlackColor,
//                         borderRadius: BorderRadius.circular(6)),
//                     child: Text(
//                       duration,
//                       style: TextStyle(
//                         color: gWhiteColor,
//                         fontSize: fontSize12,
//                         fontFamily: fontBook,
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           SizedBox(width: responsive.isMobile ? 2.w : 1.w),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   title,
//                   maxLines: 2,
//                   overflow: TextOverflow.ellipsis,
//                   style: TextStyle(
//                     color: gBlackColor,
//                     fontSize: fontSize13,
//                     fontFamily: fontBook,
//                   ),
//                 ),
//                 SizedBox(height: 1.h),
//                 Text(
//                   views,
//                   style: TextStyle(
//                     color: gHintTextColor,
//                     fontSize: fontSize12,
//                     fontFamily: fontBook,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
