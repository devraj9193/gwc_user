import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../common_divider.dart';
import '../constants.dart';

class DashboardAppBar extends StatelessWidget {
  final String? title; // ✅ NEW
  final Widget? child;
  final bool isDrawer;
  final VoidCallback? onDrawerTap;

  const DashboardAppBar({Key? key,
    this.title,
    this.child,
    this.isDrawer = false,
    this.onDrawerTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: gWhiteColor,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(8),
          topRight: Radius.circular(8),
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding:
                EdgeInsets.only(left: 1.w, top: 0.5.h, right: 2.w, bottom: 0.5.h),
            child: Row(crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                /// LEFT SIDE
                Row(crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (isDrawer)
                      InkWell(
                        onTap: onDrawerTap,
                        child: Icon(
                          Icons.menu_sharp,
                          color: gBlackColor,
                          size: 3.h,
                        ),
                      )
                    else
                      SizedBox(
                        height: 7.h,
                        child: const Image(
                          image:
                              AssetImage("assets/images/Gut wellness logo.png"),
                        ),
                      ),
                    if (title != null) ...[
                      SizedBox(width: 0.5.w),
                      Text(
                        title!,
                        style: TextStyle(
                          fontSize: fontSize14,
                          fontFamily: fontBold,
                          color: gBlackColor,
                        ),
                      ),
                    ],
                  ],
                ),

                /// RIGHT SIDE
                Row(
                  children: [
                    if (child != null) child!,
                    IconButton(
                      onPressed: () {},
                      icon: Icon(
                        Icons.notifications_outlined,
                        color: gBlackColor,
                        size: 3.5.h,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const CommonDivider(
            thickness: 1.8,
            color: kLineColor,
            opacity: 0.2,
            verticalMargin: 0,
          ),
        ],
      ),
    );
  }
}
