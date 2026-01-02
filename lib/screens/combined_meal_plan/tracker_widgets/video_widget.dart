import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import '../meal_plan_portrait_video.dart';

class VideoCardWidget extends StatelessWidget {
  final String videoUrl;
  final String? videoName;

  const VideoCardWidget({
    Key? key,
    required this.videoUrl,
    this.videoName,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => MealPlanPortraitVideo(
                videoUrl: videoUrl,
                heading: videoName ?? "Symptom Tracker",videoType: "tracker",
              ),
            ));
      },
      child: Card(
        margin: EdgeInsets.symmetric(horizontal: 3.w, vertical: 2.h),
        child: Row(
          children: [
            SizedBox(width: 2.w),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                "assets/images/meal_placeholder.png",
                height: 40,
                width: 45,
              ),
            ),
            SizedBox(width: 1.w),
            Expanded(
              child: Text(
                videoName ?? "Symptom Tracker.mp4",
                style: const TextStyle(fontFamily: 'FontBook'),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Image.asset(
                "assets/images/arrow_for_video.png",
                height: 35,
              ),
            ),
            SizedBox(width: 1.w),
          ],
        ),
      ),
    );
  }
}
