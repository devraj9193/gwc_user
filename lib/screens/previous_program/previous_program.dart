import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_customer_web/screens/previous_program/program_details_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import '../../repository/api_service.dart';
import '../../repository/dashboard_repo/gut_repository/dashboard_repository.dart';
import '../../repository/home_repo/home_repository.dart';
import '../../utils/app_config.dart';
import '../../widgets/constants.dart';
import '../../widgets/widgets.dart';
import '../notification_screen.dart';

class PreviousProgram extends StatefulWidget {
  const PreviousProgram({Key? key}) : super(key: key);

  @override
  State<PreviousProgram> createState() => _PreviousProgramState();
}

class _PreviousProgramState extends State<PreviousProgram> {
  String? badgeNotification;
  final SharedPreferences _pref = AppConfig().preferences!;
  String? currentUser;
  bool isLoading = false;

  // Dummy previous program details
  final Map<String, String> previousProgramDetails = {
    "Program Start Date": "Jan 12, 2025",
    "Improvement": "45%",
    "Appointment Date": "Feb 2, 2025",
    "PPC Date": "Feb 20, 2025",
    "Doctor": "Dr. Amith",
  };

  @override
  void initState() {
    super.initState();
    currentUser = _pref.getString(AppConfig.User_Name) ?? 'User';
  }

  String generateAvatarFromName(String string, int limitTo) {
    var buffer = StringBuffer();
    var split = string.split(' ');
    for (var i = 0; i < (limitTo); i++) {
      buffer.write(split[i][0]);
    }
    return buffer.toString();
  }

  void navigateToDetail(
    BuildContext context,
    String title,
    Map<String, String> details, {
    bool isStart = false,
    bool isAppointment = false,
    bool isImprovement = false,
    bool isPpc = false,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailScreen(
          title: title,
          details: details,
          isStart: isStart,
          isAppointment: isAppointment,
          isImprovements: isImprovement,
          isPpc: isPpc,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: gWhiteColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(left: 3.w, bottom: 1.h, top: 1.h),
              child: buildAppBar(
                () {},
                badgeNotification: badgeNotification,
                showNotificationIcon: true,
                isBackEnable: false,
                showLogo: false,
                showChild: true,
                notificationOnTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const NotificationScreen(),
                    ),
                  );
                },
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 2.5.h,
                      backgroundColor: kNumberCircleRed,
                      child: Center(
                        child: Text(
                          generateAvatarFromName("$currentUser", 2),
                          style: TextStyle(
                            color: eUser().threeBounceIndicatorColor,
                            fontFamily: eUser().userFieldLabelFont,
                            fontSize: eUser().userFieldLabelFontSize,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 2.w),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Hello..!!",
                          textAlign: TextAlign.start,
                          style: TextStyle(
                            color: eUser().mainHeadingColor,
                            fontFamily: eUser().mainHeadingFont,
                            fontSize: eUser().userFieldLabelFontSize,
                          ),
                        ),
                        SizedBox(height: 0.3.h),
                        Text(
                          "$currentUser",
                          textAlign: TextAlign.start,
                          style: TextStyle(
                            color: eUser().mainHeadingColor,
                            fontFamily: eUser().userTextFieldFont,
                            fontSize: eUser().userFieldLabelFontSize,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            isLoading
                ? Padding(
                    padding: EdgeInsets.symmetric(vertical: 25.h),
                    child: buildCircularIndicator(),
                  )
                : Expanded(
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: 3.w, vertical: 2.h),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // GestureDetector(
                            //   onTap: (){
                            //
                            //   },
                            //   child: SectionCard(
                            //     title: "Previous Program Details",
                            //     icon: Icons.event_note,
                            //     details: previousProgramDetails,
                            //   ),
                            // ),
                            SectionCard(
                              title: "Program Start Date",
                              icon: Icons.calendar_today,
                              details: const {
                                "Program Name": "Gut Health Reset",
                                "Start Date": "12 Jan 2025",
                                "Duration": "4 Weeks",
                                "Coach": "Dr. Emily Green",
                              },
                              onTap: () => navigateToDetail(
                                context,
                                "Program Start Date",
                                {
                                  "Program Name": "Gut Health Reset",
                                  "Start Date": "12 Jan 2025",
                                  "Duration": "4 Weeks",
                                  "Coach": "Dr. Emily Green",
                                },
                                isStart: true,
                              ),
                            ),
                            SectionCard(
                              title: "Appointment Date",
                              icon: Icons.event_available,
                              details: const {
                                "Date": "5 Feb 2025",
                                "Doctor": "Dr. Rachael Lee",
                              },
                              onTap: () => navigateToDetail(
                                context,
                                "Appointment Date",
                                {
                                  "Date": "5 Feb 2025",
                                  "Doctor": "Dr. Rachael Lee",
                                },
                                isAppointment: true,
                              ),
                            ),
                            SectionCard(
                              title: "% Improvement",
                              icon: Icons.trending_up,
                              details: const {
                                "Overall Improvement": "38%",
                                "Sleep": "25% better",
                                "Digestion": "45% better",
                              },
                              onTap: () => navigateToDetail(
                                context,
                                "% Improvement",
                                {
                                  "Overall Improvement": "38%",
                                  "Sleep": "25% better",
                                  "Digestion": "45% better",
                                },
                                isImprovement: true,
                              ),
                            ),
                            SectionCard(
                              title: "PPC Date",
                              icon: Icons.local_hospital,
                              details: const {
                                "Date": "12 Feb 2025",
                                "Doctor": "Dr. Michael John",
                              },
                              onTap: () => navigateToDetail(
                                context,
                                "PPC Date",
                                {
                                  "Date": "12 Feb 2025",
                                  "Doctor": "Dr. Michael John",
                                },
                                isPpc: true,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }

  final HomeRepository homeRepository = HomeRepository(
    apiClient: ApiClient(
      httpClient: http.Client(),
    ),
  );

  final GutDataRepository dashboardRepository = GutDataRepository(
    apiClient: ApiClient(
      httpClient: http.Client(),
    ),
  );
}

class SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Map<String, String> details;
  final VoidCallback onTap;

  const SectionCard({
    Key? key,
    required this.title,
    required this.icon,
    required this.details,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.only(bottom: 3.h),
      elevation: 8,
      color: gWhiteColor,
      shadowColor: gGreyColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, color: gsecondaryColor),
                  const SizedBox(width: 10),
                  Text(title,
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold)),
                  const Spacer(),
                  const Icon(Icons.arrow_forward_ios,
                      size: 16, color: Colors.grey),
                ],
              ),
              const SizedBox(height: 12),
              ...details.entries.map((entry) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text("${entry.key}: ${entry.value}"),
                  )),
            ],
          ),
        ),
      ),
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:flutter_sizer/flutter_sizer.dart';
// import 'package:gwc_customer_web/widgets/constants.dart';
//
// class PreviousProgram extends StatefulWidget {
//   const PreviousProgram({Key? key}) : super(key: key);
//
//   @override
//   State<PreviousProgram> createState() => _PreviousProgramState();
// }
//
// class _PreviousProgramState extends State<PreviousProgram> {
//   List notes = [
//     {
//       "title": 'Room Charges',
//       "description": 'Lorem lpsum is simply dummy text of the printing and typesetting industry.',
//       "color": Colors.green,
//       "author": 'Andy Cobo',
//       "time": 'Added 13:11 PM',
//       "icon": Icons.lightbulb_outline,
//     },
//     {
//       "title": 'Damages',
//       "description": 'Lorem lpsum is simply dummy text of the printing and typesetting industry.',
//       "color": Colors.pinkAccent,
//       "author": 'Bred Tyson',
//       "time": 'Added 13:11 PM',
//       "icon": Icons.find_in_page_outlined,
//     },
//     {
//       "title": 'Lost & Found',
//       "description": 'Lorem lpsum is simply dummy text of the printing and typesetting industry.',
//       "color": Colors.blueAccent,
//       "author": 'Sara Johanson',
//       "time": 'Added 13:11 PM',
//       "icon": Icons.attach_money_outlined,
//     }
//   ];
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: gWhiteColor,
//       body: SafeArea(
//         child: Column(
//           children: [
//             SizedBox(
//               height: 28.h,
//               child: Stack(
//                 children: [
//                   Container(
//                     height: 25.h,
//                     padding: const EdgeInsets.all(16.0),
//                     decoration: const BoxDecoration(
//                       gradient: LinearGradient(
//                         colors: [Color(0xFF6190E8), Color(0xFF9BCBF8)],
//                         begin: Alignment.topLeft,
//                         end: Alignment.bottomRight,
//                       ),
//                       borderRadius: BorderRadius.vertical(
//                         bottom: Radius.circular(10),
//                       ),
//                     ),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                           children: [
//                             GestureDetector(
//                               onTap: () {},
//                               child: Icon(
//                                 Icons.arrow_back_ios_new_sharp,
//                                 color: gWhiteColor,
//                                 size: 3.h,
//                               ),
//                             ),
//                             GestureDetector(
//                               onTap: () {},
//                               child: Container(
//                                 padding: EdgeInsets.symmetric(
//                                     vertical: 1.h, horizontal: 3.w),
//                                 decoration: BoxDecoration(
//                                   color: const Color(0xFF6190E8),
//                                   borderRadius: BorderRadius.circular(20),
//                                 ),
//                                 child: Text(
//                                   'Not Occupied',
//                                   style: TextStyle(
//                                     color: gWhiteColor,
//                                     fontSize: 12.dp,
//                                     fontFamily: kFontMedium,
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                         SizedBox(height: 1.5.h),
//                         Padding(
//                           padding: EdgeInsets.symmetric(horizontal: 10.w),
//                           child: Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceAround,
//                             children: [
//                               Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Row(
//                                     children: [
//                                       Container(
//                                         padding: const EdgeInsets.all(6),
//                                         margin: EdgeInsets.only(right: 1.w),
//                                         decoration: BoxDecoration(
//                                             color: gWhiteColor.withOpacity(0.2),
//                                             shape: BoxShape.circle),
//                                         child: Icon(
//                                           Icons.build,
//                                           color: gWhiteColor,
//                                           size: 1.5.h,
//                                         ),
//                                       ),
//                                       Text(
//                                         'Repair',
//                                         style: TextStyle(
//                                           fontSize: 16.dp,
//                                           color: gWhiteColor,
//                                           fontFamily: kFontMedium,
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                   Text(
//                                     'Room 101',
//                                     style: TextStyle(
//                                       fontSize: 24.dp,
//                                       color: gWhiteColor,
//                                       fontFamily: kFontMedium,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                               SizedBox(
//                                 height: 10.h,
//                                 child: VerticalDivider(
//                                   color: gWhiteColor.withOpacity(0.5),
//                                   thickness: 2,
//                                   width: 20, // Space between the widgets
//                                   indent: 10, // Top padding for the divider
//                                   endIndent:
//                                       10, // Bottom padding for the divider
//                                 ),
//                               ),
//                               Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Text(
//                                     'Helen Rodriguez',
//                                     style: TextStyle(
//                                       fontSize: 13.dp,
//                                       color: gWhiteColor,
//                                       fontFamily: kFontMedium,
//                                     ),
//                                   ),
//                                   Row(
//                                     children: [
//                                       Icon(
//                                         Icons.access_time_sharp,
//                                         color: gWhiteColor,
//                                         size: 2.5.h,
//                                       ),
//                                       SizedBox(width: 1.w),
//                                       Text(
//                                         'Due Time  15:00',
//                                         style: TextStyle(
//                                           fontSize: 12.dp,
//                                           color: gWhiteColor,
//                                           fontFamily: kFontBook,
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 ],
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   Positioned(
//                     right: 5.w,
//                     bottom: 0.h,
//                     child: Container(
//                       padding: const EdgeInsets.all(10),
//                       decoration: const BoxDecoration(
//                         color: gWhiteColor,
//                         shape: BoxShape.circle,
//                         boxShadow: [
//                           BoxShadow(
//                             color: Colors.black12,
//                             blurRadius: 5,
//                             spreadRadius: 2,
//                           ),
//                         ],
//                       ),
//                       child: Icon(
//                         Icons.edit,
//                         size: 3.h,
//                         color: const Color(0xFF9BCBF8),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             Expanded(
//               child: SingleChildScrollView(
//                 child: Padding(
//                   padding: EdgeInsets.symmetric(horizontal: 5.w),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       SizedBox(height: 3.h),
//                       // GridView.builder(
//                       //     // controller: gridController,
//                       //     scrollDirection: Axis.vertical,
//                       //     physics: const ScrollPhysics(),
//                       //     shrinkWrap: true,
//                       //     gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//                       //       mainAxisSpacing: 15,
//                       //       crossAxisSpacing: 15,
//                       //       crossAxisCount: 3,
//                       //       mainAxisExtent: 20.h,
//                       //     ),
//                       //     itemCount: notes.length,
//                       //     itemBuilder: (context, index) {
//                       //       var item = notes[index];
//                       //       return _buildFeatureIcon(
//                       //         icon: item['icon'],
//                       //         label: item['title'],
//                       //         color: item['color'].withOpacity(0.6),
//                       //       );
//                       //     }),
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                         children: [
//                           _buildFeatureIcon(
//                             icon: Icons.lightbulb_outline,
//                             label: 'Damages',
//                             color: Colors.pinkAccent.withOpacity(0.6),
//                           ),
//                           _buildFeatureIcon(
//                             icon: Icons.find_in_page_outlined,
//                             label: 'Lost & Found',
//                             color: Colors.blueAccent.withOpacity(0.6),
//                           ),
//                           _buildFeatureIcon(
//                             icon: Icons.attach_money_outlined,
//                             label: 'Room Charges',
//                             color: Colors.greenAccent.withOpacity(0.6),
//                           ),
//                         ],
//                       ),
//                       Padding(
//                         padding: EdgeInsets.only(top: 2.h),
//                         child: Text(
//                           'Notes',
//                           style: TextStyle(
//                             fontSize: 18.dp,
//                             color: gBlackColor,
//                             fontFamily: kFontMedium,
//                           ),
//                         ),
//                       ),
//                       ListView.builder(
//                           physics: const ClampingScrollPhysics(),
//                           shrinkWrap: true,
//                           reverse: true,
//                           itemCount: notes.length,
//                           itemBuilder: (_, index) {
//                             var item = notes[index];
//                             return _buildNoteCard(
//                               title: item['title'],
//                               description: item['description'],
//                               color: item['color'].withOpacity(0.1),
//                               author: item['author'],
//                               time: item['time'],
//                               icon: item['icon'],
//                               iconColor: item['color'],
//                             );
//                           }),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildFeatureIcon({
//     required IconData icon,
//     required String label,
//     required Color color,
//   }) {
//     return Column(
//       children: [
//         Container(
//           padding: const EdgeInsets.all(20),
//           decoration: BoxDecoration(
//             color: color,
//             borderRadius: BorderRadius.circular(30),
//           ),
//           child: Icon(
//             icon,
//             size: 8.h,
//             color: gWhiteColor,
//           ),
//         ),
//         SizedBox(height: 1.h),
//         Text(
//           label,
//           style: TextStyle(
//             fontSize: 12.dp,
//             fontFamily: kFontMedium,
//             color: gBlackColor,
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildNoteCard({
//     required String title,
//     required String description,
//     required Color color,
//     required String author,
//     required String time,
//     required IconData icon,
//     required Color iconColor,
//   }) {
//     return Container(
//       margin: EdgeInsets.symmetric(vertical: 1.5.h),
//       decoration: BoxDecoration(
//         color: color,
//         borderRadius: BorderRadius.circular(10),
//       ),
//       child: ListTile(
//         leading: Container(
//           padding: const EdgeInsets.all(8),
//           decoration: BoxDecoration(
//             color: iconColor,
//             borderRadius: BorderRadius.circular(10),
//           ),
//           child: Icon(
//             icon,
//             color: gWhiteColor,
//             size: 2.h,
//           ),
//         ),
//         title: Text(
//           title,
//           style: TextStyle(
//             color: iconColor,
//             fontFamily: kFontMedium,
//             fontSize: 14.dp,
//           ),
//         ),
//         subtitle: Text(
//           description,
//           style: TextStyle(
//             color: gBlackColor.withOpacity(0.5),
//             fontFamily: kFontBook,
//             fontSize: 11.dp,
//           ),
//         ),
//         trailing: Column(
//           crossAxisAlignment: CrossAxisAlignment.end,
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Text(
//               author,
//               style: TextStyle(
//                 color: gBlackColor,
//                 fontFamily: kFontBook,
//                 fontSize: 13.dp,
//               ),
//             ),
//             Text(
//               time,
//               style: TextStyle(
//                 color: gBlackColor.withOpacity(0.5),
//                 fontFamily: kFontBook,
//                 fontSize: 11.dp,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
