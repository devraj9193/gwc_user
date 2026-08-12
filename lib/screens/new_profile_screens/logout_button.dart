import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

import '../../repository/api_service.dart';
import '../../repository/login_otp_repository.dart';
import '../../utils/app_config.dart';
import '../../widgets/button_widget.dart';
import '../../widgets/constants.dart';
import '../../widgets/widgets.dart';
import '../gut_list_screens/new_stages_data.dart';
import '../user_registration/existing_user.dart';

class LogoutButton extends StatefulWidget {
  const LogoutButton({Key? key}) : super(key: key);

  @override
  State<LogoutButton> createState() => _LogoutButtonState();
}

class _LogoutButtonState extends State<LogoutButton> {
  final SharedPreferences _pref = AppConfig().preferences!;
  bool _showLogoutProgress = false;
  late StateSetter _logoutProgressState;

  final LoginOtpRepository repository = LoginOtpRepository(
    apiClient: ApiClient(httpClient: http.Client()),
  );

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => AppConfig().showSheet(
        context,
        _logoutWidget(),
        bottomSheetHeight: 45.h,
        isDismissible: true,
      ),
      child: Icon(
        Icons.logout_sharp,
        color: gBlackColor,
        size: 2.5.h,
      ),
    );
  }

  Widget _logoutWidget() {
    return StatefulBuilder(
      builder: (_, setState) {
        _logoutProgressState = setState;
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "We will miss you.",
              style: TextStyle(
                fontSize: bottomSheetHeadingFontSize,
                fontFamily: bottomSheetHeadingFontFamily,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 15),
              child: Divider(color: kLineColor, thickness: 1.2),
            ),
            Text(
              'Do you really want to logout?',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: gTextColor,
                fontSize: bottomSheetSubHeadingXFontSize,
                fontFamily: bottomSheetSubHeadingMediumFont,
              ),
            ),
            SizedBox(height: 3.h),
            _showLogoutProgress
                ? Center(child: buildCircularIndicator())
                : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ButtonWidget(
                  onPressed: _logOut,
                  text: "Yes",
                  // buttonWidth: 15.w,
                  radius: 5,
                  isLoading: false,
                ),
                SizedBox(width: 5.w),
                ButtonWidget(
                  onPressed: () => Navigator.pop(context),
                  text: "No",
                  // buttonWidth: 15.w,
                  radius: 5,
                  color: gWhiteColor,
                  textColor: gsecondaryColor,
                  isLoading: false,
                ),
              ],
            ),
            SizedBox(height: 1.h),
          ],
        );
      },
    );
  }

  Future<void> _logOut() async {
    _logoutProgressState(() => _showLogoutProgress = true);

    clearAllUserDetails();

    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const ExistingUser()),
      );
    }

    _logoutProgressState(() => _showLogoutProgress = false);
  }

  void clearAllUserDetails() {
    _pref
      ..setBool(AppConfig.isLogin, false)
      ..remove(AppConfig().BEARER_TOKEN)
      ..remove(AppConfig.User_Name)
      ..remove(AppConfig.USER_ID)
      ..remove(AppConfig.QB_USERNAME)
      ..remove(AppConfig.QB_CURRENT_USERID)
      ..remove(AppConfig.KALEYRA_USER_ID)
      ..remove(AppConfig.User_Profile)
      ..remove(AppConfig.User_Number);

    updateStageData();
  }
}
