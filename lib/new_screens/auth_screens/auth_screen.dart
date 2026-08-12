import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:pinput/pinput.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../utils/opacity_to_alpha.dart';
import '../../utils/responsive_helper.dart';
import '../../widgets/button_widget.dart';
import '../../widgets/common_divider.dart';
import '../../widgets/constants.dart';
import '../../widgets/text_field_widgets/custom_date_text_field.dart';
import '../../widgets/text_field_widgets/text_field_title.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({Key? key}) : super(key: key);

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: responsive.isDesktop ? gTapColor : gWhiteColor,
        body: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            responsive.isDesktop
                ? Center(
                    child: Container(
                      width: 30.w,
                      padding: EdgeInsets.symmetric(
                        horizontal: 2.5.w,
                        vertical: 5.h,
                      ),
                      decoration: BoxDecoration(
                        color: gWhiteColor,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: gBlackColor
                                .withAlpha(AlphaHelper.fromOpacity(0.08)),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: buildForm(),
                    ),
                  )
                : Padding(
                    padding: EdgeInsets.symmetric(horizontal: 5.w),
                    child: buildForm(),
                  ),
          ],
        ),
      ),
    );
  }

  buildForm() {
    final authProvider = Provider.of<AuthProvider>(context);
    return Form(
      key: formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image(
            fit: BoxFit.fitWidth,
            height: 15.h,
            image: const AssetImage(
              "assets/images/Gut welness logo.png",
            ),
          ),
          SizedBox(height: 5.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Text(
                'Existing User',
                style: TextStyle(
                  fontFamily: fontBold,
                  fontSize: fontSize14,
                  color: gBlackColor,
                ),
              ),
              SizedBox(width: 1.w),
              const Expanded(
                child: CommonDivider(opacity: 0.5, color: kLineColor),
              ),
            ],
          ),
          SizedBox(height: 3.h),
          LabelWidget(
            text: "Mobile / Email",
            isRequired: true,
            child: CustomTextField(
              controller: authProvider.phoneController,
              hintText: "Phone or Email",
              borderType: TextFieldBorderType.full,
              fillColor: gBgColor,
              borderClr: kLineColor.withAlpha(AlphaHelper.fromOpacity(0.3)),
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              onFieldSubmitted: (_) {},
              prefixIcon: Icons.person_outline,
              suffixWidget: authProvider.phoneController.text.isNotEmpty
                  ? InkWell(
                      onTap: () {
                        authProvider.phoneController.clear();
                      },
                      child: const Icon(
                        Icons.cancel_outlined,
                        color: gsecondaryColor,
                      ),
                    )
                  : const SizedBox(),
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
            ),
          ),
          SizedBox(height: 6.h),
          Center(
            child: ButtonWidget(
              text: 'GET OTP',
              radius: 8,
              isLoading: authProvider.isLoading(LoadingType.getOtp),
              onPressed: authProvider.isLoading(LoadingType.getOtp)
                  ? () {}
                  : () async {
                      if (formKey.currentState!.validate()) {
                        final success = await authProvider.getOtp(context);
                        if (success && context.mounted) {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            builder: (_) => const OtpBottomSheet(),
                          );
                        }
                      }
                    },
            ),
          ),
        ],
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
        color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.3)),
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
                      color: gHintTextColor
                          .withAlpha(AlphaHelper.fromOpacity(0.8)),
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
