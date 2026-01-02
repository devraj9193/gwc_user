import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_customer_web/screens/new_profile_screens/course_videos_screens/widgets/group_divider.dart';
import 'package:gwc_customer_web/widgets/widgets.dart';

import '../../../widgets/button_widget.dart';
import '../../../widgets/constants.dart';
import '../../combined_meal_plan/meal_plan_portrait_video.dart';

class CourseVideosScreen extends StatefulWidget {
  const CourseVideosScreen({Key? key}) : super(key: key);

  @override
  State<CourseVideosScreen> createState() => _CourseVideosScreenState();
}

class _CourseVideosScreenState extends State<CourseVideosScreen> {
  String imageUrl = "";

  final List<Map<String, String>> videos = [
    {
      "thumbnail": "assets/images/referearn.png",
      "duration": "24:52",
      "title": "Part 1: Introduction & Program Overview",
      "description":
          "Kickstart your Gut Journey with an introduction and what’s in store for your gut and overall wellness.",
    },
    {
      "thumbnail": "assets/images/referearn.png",
      "duration": "30:04",
      "title": "Part 2: Body Clock & Circadian Rhythm",
      "description":
          "Discover your body’s natural clock—how circadian rhythms impact digestion, energy, and daily performance.",
    },
    {
      "thumbnail": "assets/images/referearn.png",
      "duration": "18:45",
      "title": "Part 3: Body Type Insights & Mandatory Guidelines",
      "description":
          "Learn your unique body type, its needs, and essential guidelines for optimal results.",
    },
    {
      "thumbnail": "assets/images/referearn.png",
      "duration": "18:45",
      "title": "Part 4: “Eat, Rest, Thrive”",
      "description":
          "Master food choices, recovery strategies, cheat days, travel hacks, and lifestyle habits for lasting gut health.",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.only(left: 3.w, right: 3.w, top: 1.h),
              child: Column(
                children: [
                  buildAppBar(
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
                  Padding(
                    padding: EdgeInsets.only(top: 1.h, bottom: 2.h),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        "assets/images/referearn.png",
                        height: 17.h,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Card(
                    elevation: 4, // shadow
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12), // inner spacing
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          /// Square avatar
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: (imageUrl.isNotEmpty)
                                ? Image.network(
                                    imageUrl,
                                    width: 64,
                                    height: 64,
                                    fit: BoxFit.cover,
                                  )
                                : Container(
                                    width: 64,
                                    height: 64,
                                    color: Colors.grey[300],
                                    child: const Icon(
                                      Icons.person,
                                      size: 32,
                                      color: Colors.black54,
                                    ),
                                  ),
                          ),
                          SizedBox(width: 2.w),
                          Expanded(
                            child: Text(
                              "GRR-Pancha Sutra Guide",
                              style: TextStyle(
                                fontSize: fontSize17,
                                fontFamily: fontMedium,
                                color: gBlackColor,
                              ),
                            ),
                          ),

                          SizedBox(width: 2.w),
                          ElevatedButton.icon(
                            onPressed: () {
                              // open PDF
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red, // PDF-style red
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
                  // Row(
                  //   crossAxisAlignment: CrossAxisAlignment.center,
                  //   children: [
                  //     ClipRRect(
                  //       borderRadius:
                  //           BorderRadius.circular(8), // square with radius 8
                  //       child: (imageUrl.isNotEmpty)
                  //           ? Image.network(
                  //               imageUrl,
                  //               width:
                  //                   64, // same as CircleAvatar (radius 32 → diameter 64)
                  //               height: 64,
                  //               fit: BoxFit.cover,
                  //             )
                  //           : Container(
                  //               width: 64,
                  //               height: 64,
                  //               color: Colors.grey[300],
                  //               child: const Icon(
                  //                 Icons.person,
                  //                 size: 32,
                  //                 color: Colors.black54,
                  //               ),
                  //             ),
                  //     ),
                  //     SizedBox(width: 2.w),
                  //     Expanded(
                  //       child: Text(
                  //         "GRR-Pancha Sutra Guide",
                  //         style: TextStyle(
                  //           fontSize: fontSize17,
                  //           fontFamily: fontMedium,
                  //           color: gBlackColor,
                  //         ),
                  //       ),
                  //     ),
                  //     SizedBox(width: 2.w),
                  //     ButtonWidget(
                  //       onPressed: () {},
                  //       text: "view",
                  //       buttonWidth: 9.w,
                  //       radius: 8,
                  //       isLoading: false,
                  //     ),
                  //   ],
                  // ),
                ],
              ),
            ),
            const CustomGroupDivider(),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 0.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "GRR-Pancha Sutra Decoded",
                      style: TextStyle(
                        fontSize: fontSize15,
                        fontFamily: fontMedium,
                        color: gBlackColor,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Expanded(
                      child: ListView.builder(
                        itemCount: videos.length,
                        itemBuilder: (context, index) {
                          final video = videos[index];
                          return VideoTile(
                            thumbnail: video["thumbnail"]!,
                            duration: video["duration"]!,
                            title: video["title"]!,
                            views: video["description"]!,
                          );
                        },
                      ),
                    ),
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

class VideoTile extends StatelessWidget {
  final String thumbnail;
  final String duration;
  final String title;
  final String views;

  const VideoTile({
    Key? key,
    required this.thumbnail,
    required this.duration,
    required this.title,
    required this.views,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 2.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              children: [
                Image.asset(
                  thumbnail,
                  height: 15.h,
                  fit: BoxFit.cover,
                ),
                Positioned(
                  bottom: 6,
                  right: 6,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                        color: gBlackColor,
                        borderRadius: BorderRadius.circular(6)),
                    child: Text(
                      duration,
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
          ),
          SizedBox(width: 2.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: gBlackColor,
                    fontSize: fontSize13,
                    fontFamily: fontBook,
                  ),
                ),
                SizedBox(height: 1.h),
                Text(
                  views,
                  style: TextStyle(
                    color: gHintTextColor,
                    fontSize: fontSize12,
                    fontFamily: fontBook,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 2.w),
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (ctx) => MealPlanPortraitVideo(
                    videoUrl:
                        'https://gutandhealth.com/storage/uploads/users/yoga_videos/Yoga_for_Lax_Les.mp4',
                    heading: title,
                  ),
                ),
              );
            },
            icon: Icon(
              Icons.play_circle_outline_sharp,
              color: gsecondaryColor,
              size: 4.h,
            ),
          ),
        ],
      ),
    );
  }
}
