import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_customer_web/widgets/common_divider.dart';

import '../../utils/opacity_to_alpha.dart';
import '../constants.dart';

class CommonAppBarWidget extends StatelessWidget
    implements PreferredSizeWidget {
  final VoidCallback? onBackTap;
  final double? elevation;
  final String? title;
  final bool showBack;
  final bool showTitleText;
  final bool showLogo;
  final Color? backIconColor;
  final double? titleFontSize;
  final bool showDrawer;
  final VoidCallback? onDrawerTap;
  final bool isDownloading;
  final int downloadProgress;
  final Widget? customTitle;
  final Widget? customAction;
  final VoidCallback? onDownloadTap;
  final VoidCallback? onShareTap;
  final VoidCallback? onGraphTap;
  final double appBarHeight;

  const CommonAppBarWidget({
    Key? key,
    this.onBackTap,
    this.elevation = 0,
    this.title,
    this.showBack = true,
    this.showTitleText = false,
    this.showLogo = false,
    this.backIconColor,
    this.titleFontSize,
    this.showDrawer = false,
    this.onDrawerTap,
    this.isDownloading = false,
    this.downloadProgress = 0,
    this.customAction,
    this.onDownloadTap,
    this.onShareTap,
    this.onGraphTap,
    this.customTitle,
    this.appBarHeight = 8,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return PreferredSize(
      preferredSize: Size.fromHeight(appBarHeight.h),
      child: AppBar(
        elevation: elevation,
        backgroundColor: gWhiteColor,scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        centerTitle: false,
        titleSpacing: 0,
        toolbarHeight: appBarHeight.h,
        shadowColor: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.5)),

        title: customTitle ??
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (showDrawer) ...[
                  SizedBox(width: 1.w),
                  InkWell(
                    onTap: onDrawerTap,
                    child: Icon(Icons.menu, color: gBlackColor, size: 4.h),
                  ),
                ],
                if (showBack)
                  Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: Center(
                      child: InkWell(
                        onTap: onBackTap ?? () => Navigator.pop(context),
                        borderRadius: BorderRadius.circular(4),
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Icon(
                            Icons.arrow_back_ios_sharp,
                            color: backIconColor ?? gBlackColor,
                            size: 2.5.h,
                          ),
                        ),
                      ),
                    ),
                  ),
                if (showTitleText && title != null)
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(top: 2.5),
                      child: Text(
                        title!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: gBlackColor,
                          fontSize: titleFontSize ?? fontSize18,
                          fontFamily: fontMedium,
                        ),
                      ),
                    ),
                  )
                else if (showLogo)
                  Padding(
                    padding: EdgeInsets.only(left: 1.w),
                    child: Image.asset(
                      "assets/images/Gut welness logo.png",
                      height: 6.h,
                    ),
                  ),
              ],
            ),

        actions: [customAction ?? const SizedBox()],

        /// ✅ ADD THIS PART
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: CommonDivider(verticalMargin: 0, opacity: 0.5),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(appBarHeight.h);
}
