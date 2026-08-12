import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../utils/responsive_helper.dart';
import 'constants.dart';
import 'loading_indicator.dart';

class ButtonWidget extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final Color? color;
  final Color? textColor;
  final Color? loadingColor;
  final double? radius;
  final EdgeInsets? padding;
  final double? buttonHeight;
  final String? font;

  const ButtonWidget({Key? key,
    required this.text,
    required this.onPressed,
    required this.isLoading,
    this.color,
    this.textColor,
    this.loadingColor,
    this.radius,
    this.padding,
    this.buttonHeight,
    this.font,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    final buttonColor = color ?? gsecondaryColor;
    final buttonTextColor = textColor ?? gWhiteColor;
    final borderRadius = radius ?? 30.0;
    const buttonFont = fontMedium;

    return SizedBox(
      height: buttonHeight ?? 5.h, // height optional
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: buttonColor,
          padding: padding ??
              EdgeInsets.symmetric(
                  horizontal: 3.w, vertical: 1.h), // ✅ auto width
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
        ),
        onPressed: isLoading ? null : onPressed,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // 👇 reserve width using text
            Opacity(
              opacity: 0,
              child: Text(
                text,
                style: TextStyle(
                  fontFamily: buttonFont,
                  fontSize: fontSize12,
                ),
              ),
            ),

            isLoading
                ? SizedBox(
              height: 18,
              width: 40,
              child: LoadingIndicator(
                color: loadingColor ?? gWhiteColor,
                size: 15,
              ),
            )
                : Text(
              text,
              style: TextStyle(
                fontFamily: buttonFont,
                color: buttonTextColor,
                fontSize: responsive.isMobile ? fontSize11 : fontSize12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
