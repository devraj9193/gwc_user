/*
** we r not using country code picker but if we need in future than we can uncomment that line
** make visible to true for country code picker
*
****  calling api code from ui  ********

 * we need to create repository object on this class
 * need to pass the http.client from each class to that particular repository
 * create object for service class -> for service class object we need to send that created repository
 * so that it will call the api class functions from service class
 *
 * once we got response we r checking for the successModel and ErrorModel
 * here While getting api response on each screens we r checking for the runtimeType
 * if we got ErrorModel type that we r showing the error
 * if we get the success response than we r adding to that respective Model class to serialize.
 */

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_customer_web/widgets/constants.dart';
import 'package:pinput/pinput.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/button_widget.dart';

class ExistingUser extends StatefulWidget {
  const ExistingUser({Key? key}) : super(key: key);

  @override
  State<ExistingUser> createState() => _ExistingUserState();
}

class _ExistingUserState extends State<ExistingUser> {
  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: gWhiteColor,
        body: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 10.h),
                  child: Center(
                    child: Image(
                      fit: BoxFit.fitWidth,
                      height: 20.h,
                      image: const AssetImage(
                        "assets/images/Gut welness logo.png",
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 1.h),
                Form(
                  key: formKey,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 3.w),
                    child: SizedBox(
                      width: MediaQuery.of(context).size.shortestSide > 600
                          ? 40.w
                          : double.maxFinite,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 2.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Text(
                                'Existing User',
                                style: TextStyle(
                                  fontFamily: eUser().mainHeadingFont,
                                  fontSize: eUser().mainHeadingFontSize,
                                  color: eUser().mainHeadingColor,
                                ),
                              ),
                              Expanded(
                                child: Container(
                                  height: 1.0,
                                  color: kLineColor,
                                  margin:
                                      EdgeInsets.symmetric(horizontal: 1.5.w),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 3.h),
                          Text(
                            "Mobile / Email",
                            style: TextStyle(
                              fontFamily: eUser().userFieldLabelFont,
                              fontSize: eUser().userFieldLabelFontSize,
                              color: eUser().userFieldLabelColor,
                            ),
                          ),
                          SizedBox(height: 1.h),
                          TextFormField(
                            cursorColor: gPrimaryColor,
                            textAlignVertical: TextAlignVertical.center,
                            maxLength: 50, // Increase for emails
                            controller: authProvider.phoneController,
                            style: TextStyle(
                              fontFamily: eUser().userTextFieldFont,
                              fontSize: eUser().userTextFieldFontSize,
                              color: eUser().userTextFieldColor,
                            ),
                            validator: (value) {
                              if (value!.isEmpty) {
                                return 'Please enter your phone number or email';
                              } else if (!authProvider.isPhone(value) &&
                                  !authProvider.isEmail(value)) {
                                return 'Please enter a valid phone number or email';
                              } else {
                                return null;
                              }
                            },
                            decoration: InputDecoration(
                              focusedBorder: UnderlineInputBorder(
                                borderSide: BorderSide(
                                  color: eUser().focusedBorderColor,
                                  width: eUser().focusedBorderWidth,
                                ),
                              ),
                              enabledBorder:
                                  authProvider.phoneController.text.isEmpty
                                      ? null
                                      : UnderlineInputBorder(
                                          borderSide: BorderSide(
                                            color: eUser().focusedBorderColor,
                                            width: eUser().focusedBorderWidth,
                                          ),
                                        ),
                              isDense: true,
                              counterText: '',
                              contentPadding:
                                  const EdgeInsets.symmetric(horizontal: 2),
                              suffixIcon: authProvider
                                      .phoneController.text.isNotEmpty
                                  ? InkWell(
                                      onTap: () {
                                        authProvider.phoneController.clear();
                                      },
                                      child: const Icon(
                                        Icons.cancel_outlined,
                                        color: gMainColor,
                                      ),
                                    )
                                  : const SizedBox(),
                              hintText: "Phone or Email",
                              hintStyle: TextStyle(
                                fontFamily: eUser().userTextFieldHintFont,
                                color: eUser().userTextFieldHintColor,
                                fontSize: eUser().userTextFieldHintFontSize,
                              ),
                            ),
                            textInputAction: TextInputAction.next,
                            keyboardType: TextInputType.emailAddress,
                            textAlign: TextAlign.start,
                          ),
                          SizedBox(height: 5.h),
                          Center(
                            child: ButtonWidget(
                              text: 'GET OTP',
                              // buttonWidth: 25.w,
                              isLoading:
                                  authProvider.isLoading(LoadingType.getOtp),
                              onPressed: authProvider
                                      .isLoading(LoadingType.getOtp)
                                  ? () {}
                                  : () async {
                                      if (formKey.currentState!.validate()) {
                                        final success =
                                            await authProvider.getOtp(context);
                                        if (success && context.mounted) {
                                          showModalBottomSheet(
                                            context: context,
                                            isScrollControlled: true,
                                            builder: (_) =>
                                                const OtpBottomSheet(),
                                          );
                                        }
                                      }
                                    },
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
        ),
      ),
    );
  }
}

class OtpBottomSheet extends StatelessWidget {
  const OtpBottomSheet({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    double bottomSheetHeight() {
      if (WidgetsBinding.instance.window.viewInsets.bottom > 0.0) {
        return 80.h;
      } else {
        return 70.h;
      }
    }

    final defaultPinTheme = PinTheme(
      width: 45,
      height: 50,
      textStyle: TextStyle(
        fontFamily: eUser().anAccountTextFont,
        color: eUser().loginDummyTextColor,
        fontSize: eUser().loginSignupTextFontSize,
      ),
      decoration: BoxDecoration(
        color: gGreyColor.withOpacity(0.3),
        borderRadius: BorderRadius.circular(5),
      ),
    );

    return Padding(
      padding: MediaQuery.of(context).viewInsets,
      child: Container(
        decoration: const BoxDecoration(
          color: gWhiteColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        height: bottomSheetHeight(),
        child: Stack(
          children: [
            Consumer<AuthProvider>(
              builder: (context, authProvider, _) {
                return Column(
                  children: [
                    Container(
                      height: 15.h,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        color: kBottomSheetHeadYellow,
                      ),
                      child: Center(
                        child: Image.asset(
                          bsHeadStarsIcon,
                          alignment: Alignment.topRight,
                          fit: BoxFit.scaleDown,
                          width: 30.w,
                          height: 10.h,
                        ),
                      ),
                    ),
                    SizedBox(height: 7.h),
                    Flexible(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Center(
                              child: Text(
                                "SECURE WITH PIN OR\nVERIFY YOUR PHONE NUMBER",
                                style: TextStyle(
                                  fontSize: bottomSheetHeadingFontSize,
                                  fontFamily: bottomSheetHeadingFontFamily,
                                  height: 1.4,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 15),
                              child: Divider(
                                color: kLineColor,
                                thickness: 1.2,
                              ),
                            ),
                            SizedBox(height: 5.h),
                            Center(
                              child: Pinput(
                                controller: authProvider.otpController,
                                length: 6,
                                defaultPinTheme: defaultPinTheme,
                                validator: (value) {
                                  return value ==
                                          authProvider.otpController.text
                                      ? null
                                      : 'Pin is incorrect';
                                },
                                hapticFeedbackType:
                                    HapticFeedbackType.lightImpact,
                                onCompleted: (pin) {
                                  debugPrint('onCompleted: $pin');
                                },
                                onChanged: (value) {
                                  debugPrint('onChanged: $value');
                                },
                                cursor: Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Container(
                                      margin: const EdgeInsets.only(bottom: 9),
                                      width: 22,
                                      height: 1,
                                      color: eUser().loginDummyTextColor,
                                    ),
                                  ],
                                ),
                                autofillHints: kReleaseMode
                                    ? null
                                    : const [AutofillHints.oneTimeCode],
                              ),
                            ),
                            SizedBox(height: 3.h),

                            /// Countdown
                            if (authProvider.resendTimer != 0)
                              Align(
                                alignment: Alignment.centerRight,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8.0),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.timelapse_rounded,
                                          size: 12),
                                      SizedBox(width: 1.w),
                                      Text(
                                        authProvider.resendTimer.toString(),
                                        style: TextStyle(
                                          fontFamily: eUser().resendOtpFont,
                                          color: eUser().resendOtpFontColor,
                                          fontSize: eUser().resendOtpFontSize,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                            SizedBox(height: 3.h),

                            /// Hint text
                            Center(
                              child: Text(
                                "Didn't receive an OTP?",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: eUser().userTextFieldHintFont,
                                  color: (authProvider.resendTimer != 0 ||
                                          !authProvider.enableResendOtp)
                                      ? eUser().userTextFieldHintColor
                                      : eUser().resendOtpFontColor,
                                  fontSize: eUser().userTextFieldFontSize,
                                ),
                              ),
                            ),
                            SizedBox(height: 2.h),

                            /// Resend button
                            Center(
                              child: GestureDetector(
                                onTap: (authProvider.resendTimer != 0 ||
                                        !authProvider.enableResendOtp)
                                    ? null
                                    : () {
                                        authProvider.getOtp(context,
                                            isFromResend: true);
                                      },
                                child: Text(
                                  "Resend OTP",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: eUser().userFieldLabelFont,
                                    color: (authProvider.resendTimer != 0 ||
                                            !authProvider.enableResendOtp)
                                        ? eUser().userTextFieldHintColor
                                        : eUser().resendOtpFontColor,
                                    fontSize: eUser().userTextFieldFontSize,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: 2.h),

                            /// Login button
                            Center(
                              child: ButtonWidget(
                                text: 'LOGIN',
                                // buttonWidth: 18.w,
                                onPressed:
                                    authProvider.isLoading(LoadingType.login)
                                        ? () {}
                                        : () async {
                                            await authProvider.login(context);
                                          },
                                isLoading:
                                    authProvider.isLoading(LoadingType.login),
                                radius: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),

            /// Top bell icon
            Positioned(
              top: 8.h,
              left: 5,
              right: 5,
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      blurRadius: 5,
                      color: gHintTextColor.withOpacity(0.8),
                    ),
                  ],
                ),
                child: CircleAvatar(
                  maxRadius: 40.dp,
                  backgroundColor: kBottomSheetHeadCircleColor,
                  child: Image.asset(
                    bsHeadBellIcon,
                    fit: BoxFit.scaleDown,
                    width: 45,
                    height: 45,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
