import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../widgets/constants.dart';

class HoverTabItem extends StatefulWidget {
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const HoverTabItem({Key? key,
    required this.title,
    required this.isSelected,
    required this.onTap,
  }) : super(key: key);

  @override
  State<HoverTabItem> createState() => HoverTabItemState();
}

class HoverTabItemState extends State<HoverTabItem> {
  bool isHover = false;

  @override
  Widget build(BuildContext context) {
    final active = widget.isSelected || isHover;

    return MouseRegion(
      onEnter: (_) => setState(() => isHover = true),
      onExit: (_) => setState(() => isHover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          alignment: Alignment.center,
          margin: EdgeInsets.symmetric(horizontal: 0.3.w),
          decoration: BoxDecoration(
            color: active ? gWhiteColor : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            boxShadow: active
                ? [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 10,
                offset: const Offset(0, 3),
              )
            ]
                : [],
          ),
          child: AnimatedScale(
            scale: isHover ? 1.05 : 1,
            duration: const Duration(milliseconds: 200),
            child: Text(
              widget.title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: active ? kFontMedium : kFontBook,
                color: active ? gsecondaryColor : gHintTextColor,
                fontSize: active ? fontSize13 : fontSize11,
              ),
            ),
          ),
        ),
      ),
    );
  }
}