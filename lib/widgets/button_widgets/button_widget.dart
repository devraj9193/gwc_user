import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../utils/responsive_helper.dart';
import '../constants.dart';
import '../loading_indicator.dart';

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

  /// OPTIONAL ICON
  final IconData? icon;
  final Color? iconColor;
  final double? iconSize;
  final Color? borderClr;

  const ButtonWidget({
    Key? key,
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
    this.icon,
    this.iconColor,
    this.iconSize,
    this.borderClr,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    final buttonColor = color ?? gsecondaryColor;

    final buttonTextColor = textColor ?? gWhiteColor;

    final borderRadius = radius ?? 30.0;

    final buttonFont = font ?? fontMedium;

    return SizedBox(
      height: buttonHeight ?? 5.h,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: buttonColor,
          padding:
              padding ?? EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
            side: BorderSide(
              color: borderClr ?? Colors.transparent,
              width: 1,
            ),
          ),
        ),
        onPressed: isLoading ? null : onPressed,
        child: Stack(
          alignment: Alignment.center,
          children: [
            /// WIDTH RESERVE
            Opacity(
              opacity: 0,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null)
                    Padding(
                      padding: const EdgeInsets.only(
                        right: 8,
                      ),
                      child: Icon(
                        icon,
                        size: iconSize ?? 18,
                      ),
                    ),
                  Text(
                    text,
                    style: TextStyle(
                      fontFamily: buttonFont,
                      fontSize: fontSize12,
                    ),
                  ),
                ],
              ),
            ),

            isLoading
                ? SizedBox(
                    height: 18,
                    width: 40,
                    child: LoadingIndicator(
                        color: loadingColor ?? gWhiteColor, size: 15),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon != null)
                        Padding(
                          padding: const EdgeInsets.only(
                            right: 8,
                          ),
                          child: Icon(
                            icon,
                            color: iconColor ?? buttonTextColor,
                            size: iconSize ?? 18,
                          ),
                        ),
                      Text(
                        text,
                        style: TextStyle(
                          fontFamily: buttonFont,
                          color: buttonTextColor,
                          fontSize:
                              responsive.isMobile ? fontSize11 : fontSize12,
                        ),
                      ),
                    ],
                  ),
          ],
        ),
      ),
    );
  }
}
