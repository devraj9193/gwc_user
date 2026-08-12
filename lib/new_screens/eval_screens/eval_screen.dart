import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../model/login_model/login_otp_model.dart';
import '../../utils/app_config.dart';
import '../../utils/navigation_helper.dart';
import '../../utils/responsive_helper.dart';
import '../../widgets/app_bar_widgets/common_app_bar_widget.dart';
import '../../widgets/button_widget.dart';
import '../../widgets/constants.dart';
import '../../widgets/logout_widget.dart';
import 'eval_forms.dart';

class EvalScreen extends StatefulWidget {
  final bool isFromSplashScreen;
  const EvalScreen({Key? key,  this.isFromSplashScreen = false}) : super(key: key);

  @override
  State<EvalScreen> createState() => _EvalScreenState();
}

class _EvalScreenState extends State<EvalScreen> {
  final pref = AppConfig().preferences!;
  User? userDetails;

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  void loadUser() async {
    final userString = pref.getString(AppConfig().userDetails);
    if (userString != null) {
      final userMap = jsonDecode(userString);
      userDetails = User.fromJson(userMap);
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: gWhiteColor,
        appBar: CommonAppBarWidget(
          showLogo: true,
          showBack: widget.isFromSplashScreen ? false : true,
          onBackTap: () => Navigator.pop(context),
          customAction: Padding(
            padding: EdgeInsets.only(right: 2.w),
            child: const LogoutWidget(),
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(
                horizontal: responsive.isDesktop ? 25.w : 5.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Center(
                  child: Image(
                    image: const AssetImage("assets/images/eval.png"),
                    height: 25.h,
                  ),
                ),
                SizedBox(height: 5.h),
                Text(
                  "Gut Wellness Club Evaluation Form",
                  style: TextStyle(
                    fontFamily: kFontBold,
                    color: gBlackColor,
                    fontSize: fontSize18,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  "Hello ${userDetails?.name},",
                  style: TextStyle(
                    fontFamily: kFontMedium,
                    color: gHintTextColor,
                    fontSize: fontSize15,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  "Congrats on formally starting your Gut Wellness Journey!",
                  style: TextStyle(
                    fontFamily: kFontMedium,
                    color: gsecondaryColor,
                    fontSize: fontSize13,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  "Here is an evaluation form that will provide us with information that will play a critical role in evaluating your condition & assist your doctor in creating your program.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: kFontBook,
                    color: gBlackColor,
                    fontSize: fontSize11,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  "Do fill this to the best of your knowledge. All your data is confidential & is visible to only your doctors & a few team members who assist them. Time to fill 3-4 Minutes",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: kFontBook,
                    color: gBlackColor,
                    fontSize: fontSize11,
                  ),
                ),
                SizedBox(height: 5.h),
                ButtonWidget(
                  onPressed: () {
                    NavigationHelper.push(context, const EvalForms());
                  },
                  text: 'NEXT',
                  isLoading: false,
                  radius: 8,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
