import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:convex_bottom_bar/convex_bottom_bar.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../new_screens/mpg_forms/medical_feedback.dart';
import '../sample.dart';
import '../utils/app_config.dart';
import '../utils/responsive_helper.dart';
import '../widgets/constants.dart';
import 'appointment_screens/consultation_screens/medical_report_screen.dart';
import 'appointment_screens/new_screens/new_appointment_screen.dart';
import 'combined_meal_plan/combined_meal_screen.dart';
import 'combined_meal_plan/day_tracker.dart';
import 'cook_kit_shipping_screens/all_shopping_list_items.dart';
import 'cook_kit_shipping_screens/new_shipment_approved_screen.dart';
import 'cook_kit_shipping_screens/new_shopping_list_screen.dart';
import 'gut_list_screens/new_list_stages_screen.dart';
import 'medical_program_feedback_screen/card_selection.dart';
import 'medical_program_feedback_screen/experience_product_feedback.dart';
import 'medical_program_feedback_screen/program_feedback_form.dart';
import 'medical_program_feedback_screen/web_feedback_forms_screen.dart';
import 'new_profile_screens/new_profile_screen.dart';
import 'new_profile_screens/web_screens/profile_web_screen.dart';

class DashboardScreen extends StatefulWidget {
  final int index;
  const DashboardScreen({Key? key, required this.index}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final GlobalKey<ConvexAppBarState> _appBarKey =
      GlobalKey<ConvexAppBarState>();

  int _bottomNavIndex = 0;

  final int savePrevIndex = 0;

  /// this param is used to show FAB
  /// when this false than we r not showing FAB
  bool showFab = true;
  bool isReplied = false;

  @override
  void initState() {
    super.initState();
    _bottomNavIndex = kDebugMode ? 0 : widget.index;
  }

  pageCaller(int index) {
    final responsive = ScreenSizeHelper(context);

    switch (index) {
      case 0:
        {
          return kDebugMode ? const NewDsPage() : const NewDsPage();
        }
      // case 1:
      //   {
      //     return const WebFeedScreen();
      //   }
      //
      // case 2:
      //   {
      //     return kDebugMode ? const PdfViewScreen(): const TestimonialNewScreen();
      //   }
      case 1:
        {
          return responsive.isMobile || responsive.isTablet
              ? NewProfileScreen(showBadge: isReplied)
              : const ProfileWebScreen();
        }
      default:
        return const NewDsPage();
    }
  }

  // pageCaller(int index) {
  //   switch (index) {
  //     case 0:
  //       {
  //         return kDebugMode
  //             ? const CombinedPrepMealTransScreen(stage: 1)
  //             : const LevelStatus();
  //       }
  //     case 1:
  //       {
  //         return kDebugMode ? const PdfViewScreen() : const WebFeedScreen();
  //       }
  //     case 2:
  //       {
  //         return const NewDsPage();
  //       }
  //     case 3:
  //       {
  //         return kDebugMode
  //             ? const CombinedPrepMealTransScreen(stage: 4,)
  //             : const TestimonialNewScreen();
  //       }
  //     case 4:
  //       {
  //         return MediaQuery.of(context).size.shortestSide > 600
  //             ? const ProfileWebScreen()
  //             : NewProfileScreen(
  //                 showBadge: isReplied,
  //               );
  //       }
  //   }
  // }

  bool showProgress = false;
  final _pref = AppConfig().preferences!;

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        body: pageCaller(_bottomNavIndex),
        // floatingActionButton: showFab
        //     ? isReplied
        //         ? badges.Badge(
        //             badgeAnimation: const badges.BadgeAnimation.rotation(
        //               animationDuration: Duration(seconds: 1),
        //               colorChangeAnimationDuration: Duration(seconds: 1),
        //               loopAnimation: false,
        //               curve: Curves.fastOutSlowIn,
        //               colorChangeAnimationCurve: Curves.easeInCubic,
        //             ),
        //             badgeStyle: badges.BadgeStyle(
        //               shape: badges.BadgeShape.circle,
        //               badgeColor: gWhiteColor,
        //               // padding: EdgeInsets.all(5),
        //               // borderRadius: BorderRadius.circular(4),
        //               borderSide: BorderSide(
        //                   color: gsecondaryColor.withOpacity(0.7), width: 3),
        //               // borderGradient: badges.BadgeGradient.linear(
        //               //     colors: [Colors.red, Colors.black]),
        //               // badgeGradient: badges.BadgeGradient.linear(
        //               //   colors: [Colors.blue, Colors.yellow],
        //               //   begin: Alignment.topCenter,
        //               //   end: Alignment.bottomCenter,
        //               // ),
        //               elevation: 0,
        //             ),
        //             badgeContent: const Padding(
        //               padding: EdgeInsets.all(5.0),
        //               child: Text(
        //                 '1',
        //                 style: TextStyle(color: gBlackColor),
        //               ),
        //             ),
        //             child: FloatingActionButton(
        //               onPressed: () {
        //                 Navigator.push(
        //                   context,
        //                   MaterialPageRoute(
        //                     builder: (_) => TicketChatScreen(
        //                       userName:
        //                           "${_pref.getString(AppConfig.User_Name)}",
        //                       thumbNail:
        //                           "${_pref.getString(AppConfig.User_Profile)}",
        //                       ticketId:
        //                           _pref.getString(AppConfig.User_ticket_id) ??
        //                               '',
        //                       subject: '',
        //                       email: "${_pref.getString(AppConfig.User_Email)}",
        //                       ticketStatus: 1,
        //                     ),
        //                   ),
        //                 );
        //               },
        //               backgroundColor: gsecondaryColor.withOpacity(0.7),
        //               child: const ImageIcon(
        //                 AssetImage("assets/images/noun-chat-5153452.png"),
        //               ),
        //             ),
        //           )
        //         : FloatingActionButton(
        //             onPressed: () {
        //               Navigator.push(
        //                 context,
        //                 MaterialPageRoute(
        //                   builder: (_) => TicketChatScreen(
        //                     userName: "${_pref.getString(AppConfig.User_Name)}",
        //                     thumbNail:
        //                         "${_pref.getString(AppConfig.User_Profile)}",
        //                     ticketId:
        //                         _pref.getString(AppConfig.User_ticket_id) ?? '',
        //                     subject: '',
        //                     email: "${_pref.getString(AppConfig.User_Email)}",
        //                     ticketStatus: 1,
        //                   ),
        //                 ),
        //               );
        //             },
        //             backgroundColor: gsecondaryColor.withOpacity(0.7),
        //             child: const ImageIcon(
        //               AssetImage("assets/images/noun-chat-5153452.png"),
        //             ),
        //           )
        //     : null,
        // floatingActionButton: showFab
        //     ? FloatingActionButton(
        //         onPressed: () {
        //           Navigator.push(
        //             context,
        //             MaterialPageRoute(
        //               builder: (_) => TicketChatScreen(
        //                 userName: "${_pref.getString(AppConfig.User_Name)}",
        //                 thumbNail: "${_pref.getString(AppConfig.User_Profile)}",
        //                 ticketId:
        //                     "${_pref.getString(AppConfig.User_ticket_id)}",
        //                 subject: '',
        //                 email: "${_pref.getString(AppConfig.User_Email)}",
        //                 ticketStatus: 1 ?? -1,
        //               ),
        //             ),
        //           );
        //         },
        //         backgroundColor: gsecondaryColor.withOpacity(0.7),
        //         child: isReplied
        //             ? Stack(
        //                 clipBehavior: Clip.none,
        //                 children: [
        //                   const ImageIcon(
        //                     AssetImage("assets/images/noun-chat-5153452.png"),
        //                   ),
        //                   Positioned(
        //                     top: -5,
        //                     right: -10,
        //                     child: Container(
        //                       padding: EdgeInsets.all(2),
        //                       decoration: BoxDecoration(
        //                         color: Colors.blue,
        //                         borderRadius: BorderRadius.circular(3),
        //                       ),
        //                       child: Text(
        //                         'New',
        //                         style: TextStyle(
        //                             fontFamily: kFontMedium,
        //                             color: gWhiteColor,
        //                             fontSize: 6.dp,
        //                         ),
        //                       ),
        //                     ),
        //                   ),
        //                 ],
        //               )
        //             : const ImageIcon(
        //                 AssetImage("assets/images/noun-chat-5153452.png"),
        //               ),
        //       )
        //     : null,
        // floatingActionButton: showFab ? FloatingActionButton(
        //   onPressed: (showProgress) ? null : () async{
        //     setState(() {
        //       showProgress = true;
        //     });
        //     final uId =
        //     _pref.getString(AppConfig.KALEYRA_USER_ID);
        //     final res = await getAccessToken(uId!);
        //
        //     if (res.runtimeType != ErrorModel) {
        //       final accessToken = _pref.getString(
        //           AppConfig.KALEYRA_ACCESS_TOKEN);
        //
        //       final chatSuccessId = _pref.getString(
        //           AppConfig.KALEYRA_CHAT_SUCCESS_ID);
        //       print("chatSuccessId: $chatSuccessId");
        //       print("chatToken: $accessToken");
        //
        //       // when successId is null or empty than hiding FAB
        //       if(chatSuccessId == ""){
        //         setState(() {
        //           showFab = false;
        //         });
        //         print("showFab: $showFab");
        //       }
        //       // chat
        //       openKaleyraChat(
        //           uId, chatSuccessId!, accessToken!);
        //     }
        //     else {
        //       final result = res as ErrorModel;
        //       print(
        //           "get Access Token error: ${result.message}");
        //       AppConfig().showSnackbar(
        //           context, result.message ?? '',
        //           isError: true, bottomPadding: 70);
        //     }
        //     setState(() {
        //       showProgress = false;
        //     });
        //   },
        //   backgroundColor: gsecondaryColor.withOpacity(0.7),
        //   child: showProgress ?
        //   Center(child: SizedBox(
        //     height: 15,
        //     width: 15,
        //     child: CircularProgressIndicator(color: gWhiteColor,),
        //   ),)
        //       : ImageIcon(
        //     AssetImage("assets/images/noun-chat-5153452.png")
        //   ),
        // ) : null,
        bottomNavigationBar: ConvexAppBar(
          key: _appBarKey,
          style: TabStyle.react,
          backgroundColor: Colors.white,
          // curveSize: 500,
          height: 9.h,
          items: [
            // TabItem(
            //   icon: _bottomNavIndex == 0
            //       ? Image.asset(
            //           "assets/images/Group 3241.png",
            //           color: gsecondaryColor,
            //         )
            //       : Image.asset(
            //           "assets/images/Group 3844.png",
            //         ),
            // ),
            TabItem(
              icon: _bottomNavIndex == 0
                  ? Image.asset(
                      "assets/images/Group 3331.png",
                      color: gsecondaryColor,
                    )
                  : Image.asset(
                      "assets/images/Group 3848.png",
                    ),
            ),
            // TabItem(
            //   icon: _bottomNavIndex == 1
            //       ? Image.asset(
            //           "assets/images/Group 3240.png",
            //           color: gsecondaryColor,
            //         )
            //       : Image.asset(
            //           "assets/images/Group 3846.png",
            //         ),
            // ),
            //
            // TabItem(
            //   icon: _bottomNavIndex == 2
            //       ? Image.asset(
            //           "assets/images/Path 14368.png",
            //           color: gsecondaryColor,
            //         )
            //       : Image.asset(
            //           "assets/images/Group 3847.png",
            //         ),
            // ),
            TabItem(
              icon: _bottomNavIndex == 1
                  ? Image.asset(
                      "assets/images/Group 3239.png",
                      color: gsecondaryColor,
                    )
                  : Image.asset(
                      "assets/images/Group 3845.png",
                    ),
            ),
          ],
          initialActiveIndex: _bottomNavIndex,
          onTap: onChangedTab,
        ),
      ),
    );
  }

  void onChangedTab(int index) {
    final chatSuccessId = _pref.getString(AppConfig.KALEYRA_CHAT_SUCCESS_ID);
    print("chatSuccessId: $chatSuccessId");
    setState(() {
      _bottomNavIndex = index;
      if (_bottomNavIndex == 2 || chatSuccessId == "") {
        showFab = false;
      } else {
        showFab = true;
      }
    });
  }

  /// on back button press if we r in other index except 2
  /// than we r moving to 2nd index
  Future<bool> _onWillPop() {
    print('back pressed');
    print("_bottomNavIndex: $_bottomNavIndex");
    setState(() {
      if (_bottomNavIndex != 0) {
        if (_bottomNavIndex > savePrevIndex ||
            _bottomNavIndex < savePrevIndex) {
          _bottomNavIndex = savePrevIndex;
          _appBarKey.currentState!.animateTo(_bottomNavIndex);
          setState(() {});
        } else {
          _bottomNavIndex = 0;
          _appBarKey.currentState!.animateTo(_bottomNavIndex);
          setState(() {});
        }
      } else {
        // AppConfig().showSheet(
        //   context,
        //   const ExitWidget(),
        //   bottomSheetHeight: 45.h,
        //   isDismissible: true,
        // );
      }
    });
    return Future.value(false);
  }
}
