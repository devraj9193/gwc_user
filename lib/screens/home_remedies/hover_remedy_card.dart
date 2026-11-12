import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_customer_web/widgets/iamge_picker_widget/thumbnail_view.dart';

import '../../model/home_remedies_model/home_remedies_model.dart';
import '../../utils/responsive_helper.dart';
import '../../widgets/constants.dart';

class HoverRemedyCard extends StatefulWidget {
  final bool isSelected;
  final HomeRemedy details;
  final VoidCallback onTap;

  const HoverRemedyCard({
    Key? key,
    required this.isSelected,
    required this.details,
    required this.onTap,
  }) : super(key: key);

  @override
  State<HoverRemedyCard> createState() => HoverRemedyCardState();
}

class HoverRemedyCardState extends State<HoverRemedyCard> {
  bool isHover = false;

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return MouseRegion(
      onEnter: (_) => setState(() => isHover = true),
      onExit: (_) => setState(() => isHover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          transform: Matrix4.identity()
            ..translate(0.0, isHover ? -6.0 : 0.0)
            ..scale(isHover ? 1.03 : 1.0),
          child: Container(
            decoration: BoxDecoration(
              color: responsive.isDesktop
                  ? widget.isSelected
                      ? gsecondaryColor
                      : gWhiteColor
                  : gWhiteColor,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(
                      isHover ? 0.15 : 0.08), // 🔥 stronger on hover
                  blurRadius: isHover ? 12 : 1,
                  spreadRadius: isHover ? 2 : 0,
                  offset: const Offset(2, 5),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  height: 13.h,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: gsecondaryColor.withOpacity(0.05),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(12),
                      topRight: Radius.circular(12),
                    ),
                  ),
                  child: Center(
                    child:
                    ThumbnailView(
                      context: context,
                      imageUrl: widget.details.thumbnail,
                      fileName: widget.details.name,
                      fit: BoxFit.contain,
                      onTap: widget.onTap,
                    ),
                  ),
                ),
                SizedBox(height: 1.5.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 1.w),
                  child: Text(
                    widget.details.name.toString(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: kFontBold,
                      color: responsive.isDesktop
                          ? widget.isSelected
                              ? gWhiteColor
                              : gBlackColor
                          : gBlackColor,
                      fontSize: 12.dp,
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
