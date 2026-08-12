import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../../utils/responsive_helper.dart';
import '../../../widgets/constants.dart';

class QuestionCardWidget extends StatelessWidget {
  final String title;
  final String? notes;
  final bool isRequired;
  final Color clr;
  final Widget child;
  final double? size;
  final String? font;

  /// 🔥 NEW
  final bool isRow; // row or column layout
  final bool isAlignCenter;

  const QuestionCardWidget({
    Key? key,
    required this.title,
    this.notes,
    this.isRequired = true,
    this.clr = gHintTextColor,
    required this.child,
    this.size,
    this.isRow = false,
    this.isAlignCenter = false,
    this.font = fontMedium,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: responsive.isDesktop ? 1.8.w : 4.w,
        vertical: 2.4.h,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xffE8EDF3),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            textAlign: isAlignCenter ? TextAlign.center : TextAlign.start,
            text: TextSpan(
              text: title,
              style: TextStyle(
                fontSize: fontSize13,
                fontFamily: kFontMedium,
                color: const Color(0xff0B132B),
              ),
              children: isRequired
                  ? const [
                      TextSpan(
                        text: ' *',
                        style: TextStyle(color: gsecondaryColor),
                      )
                    ]
                  : [],
            ),
          ),
          if (notes != null && notes!.isNotEmpty) ...[
            SizedBox(height: 1.h),
            Text(
              "Note: $notes",
              textAlign: TextAlign.start,
              style: TextStyle(
                fontFamily: kFontBook,
                color: gGreyColor,
                height: 1.3,
                fontSize: fontSize11,
              ),
            ),
          ],
          SizedBox(height: 1.h),
          child,
        ],
      ),
    );
  }
}
