import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_customer_web/widgets/button_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../screens/gut_list_screens/new_stages_data.dart';
import '../screens/user_registration/existing_user.dart';
import '../utils/app_config.dart';
import '../utils/responsive_helper.dart';
import 'common_dialog.dart';
import 'constants.dart';

class LogoutWidget extends StatefulWidget {
  const LogoutWidget({Key? key}) : super(key: key);

  @override
  State<LogoutWidget> createState() => _LogoutWidgetState();
}

class _LogoutWidgetState extends State<LogoutWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _rotationAnimation = Tween<double>(
      begin: 0,
      end: 0.08,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return AnimatedBuilder(
      animation: _rotationAnimation,
      builder: (context, child) {
        return Transform.rotate(
          angle: _rotationAnimation.value,
          child: child,
        );
      },
      child: GestureDetector(
        onTap: () {
          showGeneralDialog(
            context: context,
            barrierDismissible: true,
            barrierLabel: "Logout Dialog",
            barrierColor: Colors.black.withOpacity(0.45),
            transitionDuration: const Duration(milliseconds: 400),
            pageBuilder: (
                context,
                animation,
                secondaryAnimation,
                ) {
              return const SizedBox();
            },
            transitionBuilder:
                (context, animation, secondaryAnimation, child) {

              final curvedAnimation = CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutBack,
              );

              return FadeTransition(
                opacity: animation,
                child: ScaleTransition(
                  scale: curvedAnimation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.1),
                      end: Offset.zero,
                    ).animate(curvedAnimation),
                    child: Center(
                      child: CommonDialog(
                        title: "Logout",
                        width: responsive.isDesktop ? 40 : double.maxFinite,
                        isButtons: false,
                        radius: 22,
                        content: logoutPopup(),
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: gWhiteColor,
            shape: BoxShape.circle,
            border: Border.all(
              color: borderColor,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 2,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Icon(
            Icons.logout_rounded,
            size: 2.h,
            color: Colors.grey.shade700,
          ),
        ),
      ),
    );
  }

  Widget logoutPopup() {
    final responsive = ResponsiveHelper(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: responsive.isMobile ? 9.h : 10.h,
          width: responsive.isMobile ? 9.h : 10.h,
          decoration: BoxDecoration(
            color: Colors.red.withOpacity(0.08),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.logout_rounded,
            color: Colors.red,
            size: responsive.isMobile ? 4.h : 4.5.h,
          ),
        ),

        SizedBox(height: 2.h),

        Text(
          "We will miss you 👋",
          style: TextStyle(
            fontSize:
            responsive.isMobile ? 16.sp : 13.sp,
            fontFamily: bottomSheetHeadingFontFamily,
            fontWeight: FontWeight.w700,
            color: Colors.black87,
          ),
          textAlign: TextAlign.center,
        ),

        SizedBox(height: 1.h),

        Text(
          "Do you really want to logout from your account?",
          textAlign: TextAlign.center,
          style: TextStyle(
            color: gTextColor,
            fontSize:
            responsive.isMobile ? 11.sp : 9.sp,
            fontFamily: bottomSheetSubHeadingMediumFont,
            height: 1.5,
          ),
        ),

        SizedBox(height: 3.h),
        Row(
          mainAxisAlignment:
          MainAxisAlignment.center,
          children: [
            ButtonWidget(
              onPressed: () async {
                logOut();
                // context
                //     .read<AuthProvider>()
                //     .logout(context);
              },
              text: "Yes, Logout",
              isLoading: false,
              radius: 8,
            ),
            SizedBox(width: 2.w),
            ButtonWidget(
              onPressed: () {
                Navigator.pop(context);
              },
              text: "Cancel",
              isLoading: false,
              radius: 8,
              color: gWhiteColor,
              textColor: gsecondaryColor,
            ),
          ],
        ),
        SizedBox(height: 4.h),
      ],
    );
  }

  void logOut() async {
    clearAllUserDetails();
    Navigator.of(context).pushReplacement(MaterialPageRoute(
      builder: (context) => const ExistingUser(),
    ));
  }

  final SharedPreferences _pref = AppConfig().preferences!;

  clearAllUserDetails() {
    _pref.setBool(AppConfig.isLogin, false);
    _pref.remove(AppConfig().BEARER_TOKEN);

    _pref.remove(AppConfig.User_Name);
    _pref.remove(AppConfig.USER_ID);
    _pref.remove(AppConfig.QB_USERNAME);
    _pref.remove(AppConfig.QB_CURRENT_USERID);
    _pref.remove(AppConfig.KALEYRA_USER_ID);
    _pref.remove(AppConfig.User_Name);
    _pref.remove(AppConfig.User_Profile);
    _pref.remove(AppConfig.User_Number);

    updateStageData();
  }
}

// import 'package:flutter/material.dart';
// import 'package:flutter_sizer/flutter_sizer.dart';
// import 'package:gwc_customer_web/widgets/button_widget.dart';
// import 'package:provider/provider.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// import '../controllers/providers/auth_provider.dart';
// import '../screens/gut_list_screens/new_stages_data.dart';
// import '../screens/user_registration/existing_user.dart';
// import '../utils/app_config.dart';
// import '../utils/responsive_helper.dart';
// import 'common_dialog.dart';
// import 'constants.dart';
//
// class LogoutWidget extends StatefulWidget {
//   const LogoutWidget({Key? key}) : super(key: key);
//
//   @override
//   State<LogoutWidget> createState() => _LogoutWidgetState();
// }
//
// class _LogoutWidgetState extends State<LogoutWidget> {
//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);
//
//     return GestureDetector(
//       onTap: () {
//         showGeneralDialog(
//           context: context,
//           barrierDismissible: true,
//           barrierColor: Colors.black.withOpacity(0.4),
//           transitionDuration: const Duration(milliseconds: 300),
//           pageBuilder: (
//             context,
//             animation,
//             secondaryAnimation,
//           ) {
//             return const SizedBox();
//           },
//           transitionBuilder: (context, animation, secondaryAnimation, child) {
//             final curved = Curves.easeOutBack.transform(animation.value);
//
//             return Transform.scale(
//               scale: curved,
//               child: Opacity(
//                 opacity: animation.value,
//                 child: Center(
//                   child: CommonDialog(
//                     title: "LogOut",
//                     width: responsive.isDesktop ? 30 : double.maxFinite,
//                     isButtons: false,
//                     radius: 20,
//                     content: logoutPopup(),
//                   ),
//                 ),
//               ),
//             );
//           },
//         );
//         // AppConfig().showSheet(
//         //   context,
//         //   const logoutPopup(),
//         //   bottomSheetHeight: 45.h,
//         //   isDismissible: true,
//         // );
//       },
//       child: Container(
//         padding: const EdgeInsets.all(5),
//         decoration: BoxDecoration(
//             color: gWhiteColor,
//             border: Border.all(color: borderColor),
//             shape: BoxShape.circle),
//         child: Icon(
//           Icons.logout,
//           size: 2.h,
//           color: Colors.grey,
//         ),
//       ),
//     );
//   }
//
//   logoutPopup() {
//     return StatefulBuilder(builder: (_, setstate) {
//       return Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Center(
//             child: Text(
//               "We will miss you.",
//               style: TextStyle(
//                   fontSize: bottomSheetHeadingFontSize,
//                   fontFamily: bottomSheetHeadingFontFamily,
//                   height: 1.4),
//               textAlign: TextAlign.center,
//             ),
//           ),
//           const Padding(
//             padding: EdgeInsets.symmetric(horizontal: 15),
//             child: Divider(
//               color: kLineColor,
//               thickness: 1.2,
//             ),
//           ),
//           Center(
//             child: Text(
//               'Do you really want to logout?',
//               textAlign: TextAlign.center,
//               style: TextStyle(
//                 color: gTextColor,
//                 fontSize: bottomSheetSubHeadingXFontSize,
//                 fontFamily: bottomSheetSubHeadingMediumFont,
//               ),
//             ),
//           ),
//           SizedBox(height: 5.h),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               ButtonWidget(
//                 onPressed: () async {
//                   context.read<AuthProvider>().logOut(context);
//                 },
//                 text: "Yes",
//                 isLoading: false,
//                 radius: 5,
//               ),
//               // ButtonWidget(
//               //   onPressed: () async {
//               //     logOut();
//               //     return;
//               //   },
//               //   text: "Yes",
//               //   isLoading: false,
//               //   radius: 5,
//               //   // buttonWidth: MediaQuery.of(context).size.shortestSide > 600
//               //   //     ? 7.w : 15.w,
//               // ),
//               SizedBox(width: 5.w),
//               ButtonWidget(
//                 onPressed: () async {
//                   Navigator.pop(context);
//                   return;
//                 },
//                 text: "No",
//                 isLoading: false,
//                 radius: 5,
//                 // buttonWidth: MediaQuery.of(context).size.shortestSide > 600
//                 //     ? 7.w : 15.w,
//                 color: gWhiteColor,
//                 textColor: gsecondaryColor,
//               ),
//             ],
//           ),
//           SizedBox(height: 1.h)
//         ],
//       );
//     });
//   }
//
//   void logOut() async {
//     clearAllUserDetails();
//     Navigator.of(context).pushReplacement(MaterialPageRoute(
//       builder: (context) => const ExistingUser(),
//     ));
//   }
//
//   final SharedPreferences _pref = AppConfig().preferences!;
//
//   clearAllUserDetails() {
//     _pref.setBool(AppConfig.isLogin, false);
//     _pref.remove(AppConfig().BEARER_TOKEN);
//
//     _pref.remove(AppConfig.User_Name);
//     _pref.remove(AppConfig.USER_ID);
//     _pref.remove(AppConfig.QB_USERNAME);
//     _pref.remove(AppConfig.QB_CURRENT_USERID);
//     _pref.remove(AppConfig.KALEYRA_USER_ID);
//     _pref.remove(AppConfig.User_Name);
//     _pref.remove(AppConfig.User_Profile);
//     _pref.remove(AppConfig.User_Number);
//
//     updateStageData();
//   }
// }
