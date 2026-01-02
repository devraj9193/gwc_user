import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_customer_web/widgets/constants.dart';

import '../../../../utils/responsive_helper.dart';

class DetailItem extends StatelessWidget {
  final String label;
  final String value;
  final bool isColumn; // optional override
  final Color color;
  const DetailItem({
    Key? key,
    required this.label,
    required this.value,
    this.isColumn = false,
    this.color = gHintTextColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return Padding(
      padding: EdgeInsets.only(bottom: 1.5.h),
      child: isColumn
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: fontBook,
                    color: color,
                    fontSize: fontSize13,
                  ),
                ),
                SizedBox(height: 1.h),
                Text(
                  value,
                  style: TextStyle(
                    fontFamily: fontMedium,
                    color: gBlackColor,
                    fontSize: fontSize13,
                  ),
                ),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: responsive.isMobile
                      ? 40.w : 16.w,
                  child: Text(
                    label,
                    style: TextStyle(
                      fontFamily: fontBook,
                      color: gHintTextColor,
                      fontSize: fontSize13,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    value,
                    style: TextStyle(
                      fontFamily: fontMedium,
                      color: gBlackColor,
                      fontSize: fontSize13,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
