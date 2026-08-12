import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../../utils/responsive_helper.dart';
import '../../../widgets/app_bar_widgets/common_app_bar_widget.dart';
import '../../../widgets/button_widget.dart';
import '../../../widgets/constants.dart';

class CheckUserReportsScreen extends StatefulWidget {
  const CheckUserReportsScreen({Key? key}) : super(key: key);

  @override
  State<CheckUserReportsScreen> createState() => _CheckUserReportsScreenState();
}

class _CheckUserReportsScreenState extends State<CheckUserReportsScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;
  late Animation<double> floatingAnimation;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    floatingAnimation = Tween<double>(
      begin: -8,
      end: 8,
    ).animate(
      CurvedAnimation(
        parent: controller,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: const Color(0xfff8f6f7),
        appBar: CommonAppBarWidget(
          showLogo: true,
          onBackTap: () {
            Navigator.pop(context);
          },
        ),
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 2.h),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(height: 3.h),

                  /// =========================
                  /// TOP IMAGE SECTION
                  /// =========================
                  AnimatedBuilder(
                    animation: floatingAnimation,
                    builder: (_, child) {
                      return Transform.translate(
                        offset: Offset(
                          0,
                          floatingAnimation.value,
                        ),
                        child: child,
                      );
                    },
                    child: Image.asset(
                      "assets/images/chk_user_report.png",
                      fit: BoxFit.cover,
                      height:  40.h,
                    ),
                  ),

                  SizedBox(height: 4.h),

                  /// =========================
                  /// TITLE
                  /// =========================
                  Text(
                    "Reports Uploaded,",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: fontSize25,
                      fontFamily: fontBold,
                      color: const Color(0xff1e2f5d),
                    ),
                  ).animate().fadeIn(duration: 500.ms).slideY(
                        begin: 0.4,
                        end: 0,
                        duration: 500.ms,
                      ),

                  SizedBox(height: 0.5.h),

                  Text(
                    "awaiting your doctor response",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: fontSize20,
                      fontFamily: fontMedium,
                      color: gsecondaryColor,
                    ),
                  ).animate(delay: 200.ms).fadeIn(duration: 500.ms).slideY(
                        begin: 0.4,
                        end: 0,
                        duration: 500.ms,
                      ),

                  SizedBox(height: 2.h),

                  /// =========================
                  /// DESCRIPTION
                  /// =========================
                  Text(
                    "Please Allow 24 Hours",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: fontSize11,
                      fontFamily: fontBook,
                      color: const Color(0xff7b88a8),
                    ),
                  ).animate(delay: 350.ms).fadeIn(duration: 500.ms),

                  SizedBox(height: 4.h),

                  /// =========================
                  /// BUTTON
                  /// =========================
                  ButtonWidget(
                    text: 'Got It',
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    isLoading: false,
                    radius: 8,
                  ).animate(delay: 500.ms).fadeIn(duration: 500.ms).scale(
                        begin: const Offset(0.9, 0.9),
                        end: const Offset(1, 1),
                      ),

                  SizedBox(height: 4.h),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
