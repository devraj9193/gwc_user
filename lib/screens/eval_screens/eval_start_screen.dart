import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../utils/app_config.dart';
import '../../utils/navigation_helper.dart';
import '../../widgets/button_widget.dart';
import '../../widgets/constants.dart';
import '../../widgets/widgets.dart';
import '../../widgets/exit_widget.dart';
import '../new_profile_screens/logout_button.dart';
import 'eval_forms_screen.dart';

class EvalStartScreen extends StatefulWidget {
  final bool isFromSplashScreen;
  const EvalStartScreen({Key? key, this.isFromSplashScreen = false})
      : super(key: key);

  @override
  State<EvalStartScreen> createState() => _EvalStartScreenState();
}

class _EvalStartScreenState extends State<EvalStartScreen> {
  final SharedPreferences _pref = AppConfig().preferences!;
  late final String _currentUser;

  @override
  void initState() {
    super.initState();
    _currentUser = _pref.getString(AppConfig.User_Name) ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: SafeArea(
        child: Scaffold(
          body: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                buildAppBar(
                  widget.isFromSplashScreen
                      ? () {}
                      : () => Navigator.pop(context),
                  actions: const [LogoutButton()],
                  customAction: true,
                  isBackEnable: false,
                ),
                Center(
                  child: Image(
                    image: const AssetImage(
                      "assets/images/eval.png",
                    ),
                    height: 35.h,
                  ),
                ),
                Text(
                  "Gut Wellness Club Evaluation Form",
                  style: TextStyle(
                    fontFamily: kFontBold,
                    color: kTextColor,
                    fontSize: 16.dp,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  "Hello $_currentUser,",
                  style: TextStyle(
                    fontFamily: kFontMedium,
                    color: gHintTextColor,
                    fontSize: 14.dp,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  "Congrats on formally starting your Gut Wellness Journey!\n\nHere is an evaluation form that will provide us with information that will play a critical role in evaluating your condition & assist your doctor in creating your program.\n\nDo fill this to the best of your knowledge. All your data is confidential & is visible to only your doctors & a few team members who assist them. Time to fill 3-4 Minutes",
                  style: TextStyle(
                    fontFamily: kFontBook,
                    color: kTextColor,
                    fontSize: 13.dp,
                  ),
                ),
                SizedBox(height: 3.h),
                Center(
                  child: ButtonWidget(
                    text: 'NEXT',
                    // buttonWidth: 20.w,
                    isLoading: false,
                    onPressed: () {
                      NavigationHelper.push(context, const EvalFormsScreen());
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<bool> _onWillPop() async {
    return widget.isFromSplashScreen
        ? AppConfig().showSheet(
            context,
            const ExitWidget(),
            bottomSheetHeight: 45.h,
          )
        : true;
  }
}
