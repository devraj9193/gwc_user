import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../../model/combined_meal_model/meal_slot_model.dart';
import '../../../widgets/constants.dart';
import 'meal_details.dart';

class MealCardItem extends StatelessWidget {
  final MealSlot item;
  final bool isActive;
  final double avatarRadius;
  final double bottomHeight;
  final VoidCallback? onTap;

  const MealCardItem({
    Key? key,
    required this.item,
    this.isActive = true,
    this.avatarRadius = 70,
    this.bottomHeight = 0,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap ??
              () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (ct) => MealDetailScreen(item: item)),
            );
          },
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          AnimatedOpacity(
            opacity: isActive ? 1.0 : 0.3,
            duration: const Duration(milliseconds: 300),
            child: Container(
              margin: EdgeInsets.only(top: avatarRadius + 10), // space for image
              padding: EdgeInsets.only(
                  bottom: 0.h, left: 5.w, right: 2.w, top: 6.h),
              decoration: BoxDecoration(
                color: const Color(0xFFFF784F),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    item.name ?? '',
                    style: TextStyle(
                      fontSize: 18.dp,
                      fontFamily: kFontMedium,
                      color: gWhiteColor,
                    ),
                  ),
                  SizedBox(height: 1.h),
                  if ((item.benefits ?? '').isNotEmpty)
                    buildBenefitText(item.benefits ?? ''),
                  SizedBox(height: bottomHeight),
                ],
              ),
            ),
          ),
          Material(
            elevation: 10,
            shape: const CircleBorder(),
            shadowColor: gBlackColor.withOpacity(0.6),
            child: CircleAvatar(
              radius: avatarRadius,
              backgroundColor: gWhiteColor,
              child: ClipOval(
                child: Image.network(
                  item.itemPhoto ?? '',
                  fit: BoxFit.cover,
                  width: avatarRadius * 2,
                  height: avatarRadius * 2,
                  errorBuilder: (context, error, stackTrace) {
                    return Image.asset(
                      'assets/images/meal_placeholder.png',
                      fit: BoxFit.cover,
                      width: avatarRadius * 2,
                      height: avatarRadius * 2,
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );

  }

  Widget buildBenefitText(String? rawText) {
    final cleanText = (rawText ?? "")
        .replaceAll("*", "")
        .replaceAll("\n", " ")
        .replaceAll(RegExp(r'\s+'), " ") // normalize spaces
        .trim();

    return LayoutBuilder(
      builder: (context, constraints) {
        final style = TextStyle(
          fontSize: 14.dp,
          fontFamily: kFontBook,
          color: gWhiteColor,
        );

        final span = TextSpan(text: cleanText, style: style);

        final tp = TextPainter(
          text: span,
          maxLines: 2,
          textDirection: TextDirection.ltr,
        )..layout(maxWidth: constraints.maxWidth);

        final isOverflow = tp.didExceedMaxLines;

        if (!isOverflow) {
          return Text(cleanText, style: style, maxLines: 2, overflow: TextOverflow.ellipsis);
        }

        // Truncate text to fit "... View More" at end
        const viewMoreText = " View More";
        final text = cleanText;
        String displayText = text;

        for (int i = text.length; i > 0; i--) {
          final testText = text.substring(0, i) + "..." + viewMoreText;
          final testSpan = TextSpan(text: testText, style: style);
          final testTp = TextPainter(
            text: testSpan,
            maxLines: 2,
            textDirection: TextDirection.ltr,
          )..layout(maxWidth: constraints.maxWidth);

          if (!testTp.didExceedMaxLines) {
            displayText = text.substring(0, i);
            break;
          }
        }

        return Text.rich(
          TextSpan(
            text: "$displayText...",
            style: style,
            children: [
              TextSpan(
                text: viewMoreText,
                style: style.copyWith(
                  color: gsecondaryColor,
                  fontFamily: kFontMedium,
                  fontSize: 14.dp,
                ),
                recognizer: TapGestureRecognizer()
                  ..onTap = () {
                    showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        content: Text(
                          rawText.toString(),
                          style: TextStyle(
                            fontSize: 14.dp,
                            fontFamily: kFontBook,
                          ),
                        ),
                      ),
                    );
                  },
              ),
            ],
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        );
      },
    );
  }

}
