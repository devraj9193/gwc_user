import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../../widgets/constants.dart';
import '../../../widgets/hover_wrapper.dart';

class HoverGridItem extends StatefulWidget {
  final dynamic item;
  final VoidCallback onTap;

  const HoverGridItem({
    Key? key,
    required this.item,
    required this.onTap,
  }) : super(key: key);

  @override
  State<HoverGridItem> createState() => HoverGridItemState();
}

class HoverGridItemState extends State<HoverGridItem> {
  bool isHover = false;

  @override
  Widget build(BuildContext context) {
    return HoverWrapper(
        onTap: widget.onTap,
        builder: (isHover) {
          return Card(
            elevation: isHover ? 8 : 3,
            shadowColor: Colors.black.withOpacity(isHover ? 0.5 : 0.1),
            margin: EdgeInsets.zero,
            color: gWhiteColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: const BorderSide(color: borderColor),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: widget.onTap,

              /// 🔥 REMOVE ALL MATERIAL OVERLAY COLORS
              hoverColor: Colors.transparent,
              splashColor: Colors.transparent,
              highlightColor: Colors.transparent,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    /// IMAGE
                    ColorFiltered(
                      colorFilter: isHover
                          ? const ColorFilter.mode(
                              Colors.transparent,
                              BlendMode.multiply,
                            )
                          : const ColorFilter.matrix(
                              [
                                0.2126,
                                0.7152,
                                0.0722,
                                0,
                                0,
                                0.2126,
                                0.7152,
                                0.0722,
                                0,
                                0,
                                0.2126,
                                0.7152,
                                0.0722,
                                0,
                                0,
                                0,
                                0,
                                0,
                                1,
                                0,
                              ],
                            ),
                      child: Opacity(
                        opacity: isHover
                            ? 1.0
                            : 0.5, // 👈 faded look like your image
                        child: Image.asset(
                          widget.item.assetImage,
                          height: 8.h,
                          fit: BoxFit.scaleDown,
                        ),
                      ),
                    ),

                    SizedBox(height: 2.h),

                    /// TEXT
                    Text(
                      widget.item.name,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: fontSize12,
                        fontFamily: fontMedium,
                        color: isHover ? gBlackColor : gHintTextColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        });
  }
}
