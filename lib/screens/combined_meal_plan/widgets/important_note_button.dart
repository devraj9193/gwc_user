import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:gwc_customer_web/widgets/constants.dart';
import 'package:marquee/marquee.dart';

import '../../../utils/responsive_helper.dart';
import '../../../widgets/common_dialog.dart';

class ImportantNoteButton extends StatelessWidget {
  final String title;
  final String note;
  const ImportantNoteButton({
    Key? key,
    required this.title,
    required this.note,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return GestureDetector(
      onTap: () {

        showGeneralDialog(
          context: context,
          barrierDismissible: true,
          barrierLabel: "Product",
          barrierColor: Colors.black.withOpacity(0.4),
          transitionDuration: const Duration(milliseconds: 300),

          pageBuilder: (
              context,
              animation,
              secondaryAnimation,
              ) {
            return const SizedBox();
          },

          transitionBuilder:
              (context, animation, secondaryAnimation, child) {

            final curved =
            Curves.easeOutBack.transform(animation.value);

            return Transform.scale(
              scale: curved,

              child: Opacity(
                opacity: animation.value,

                child: Center(
                  child: CommonDialog(
                    title: title,
                    width: responsive.isDesktop
                        ? 30
                        : double.maxFinite,

                    isButtons: false,
                    radius: 20,

                    content: Column(
                      children: [

                        Align(
                          alignment: Alignment.topLeft,

                          child: Text(
                            'Important Note : ',

                            style: TextStyle(
                              fontFamily:
                              eUser().mainHeadingFont,

                              color:
                              eUser().mainHeadingColor,

                              fontSize:
                              eUser().mainHeadingFontSize,
                            ),
                          ),
                        ),

                        SizedBox(height: 1.5.h),

                        Align(
                          alignment: Alignment.center,

                          child: HtmlWidget(
                            note,

                            textStyle: TextStyle(
                              fontFamily: fontMedium,
                              fontSize: fontSize12,
                              color: gBlackColor,
                            ),
                          ),
                        ),

                        SizedBox(height: 2.5.h),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },

      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xffFFF8E8),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.orange.shade300,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.orange.shade700,
                  size: 22,
                ),
                const SizedBox(width: 8),
                Text(
                  "Important Instructions",
                  style: TextStyle(
                    fontFamily: fontBold,
                    fontSize: 15,
                    color: Colors.orange.shade900,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            ..._extractBulletPoints(note).take(1).map(
                  (e) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Icon(
                        Icons.circle,
                        size: 6,
                        color: Colors.orange.shade800,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        e,
                        style: TextStyle(
                          fontFamily: fontMedium,
                          fontSize: fontSize12,
                          color: gBlackColor,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            if (_extractBulletPoints(note).length > 3)
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  "Tap to read more",
                  style: TextStyle(
                    color: gsecondaryColor,
                    fontFamily: fontBold,
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        ),
      ),

      // child: Container(
      //
      //   height: 5.5.h,
      //
      //   decoration: BoxDecoration(
      //     color: Colors.orange.shade50,
      //
      //     borderRadius: BorderRadius.circular(10),
      //
      //     border: Border.all(
      //       color: Colors.orange.shade200,
      //     ),
      //   ),
      //
      //   child: Row(
      //
      //     children: [
      //
      //       Container(
      //
      //         padding: EdgeInsets.symmetric(
      //           horizontal: 1.w,
      //         ),
      //
      //         child: Icon(
      //           Icons.warning_amber_rounded,
      //           color: Colors.orange,
      //           size: 2.5.h,
      //         ),
      //       ),
      //
      //       Expanded(
      //         child: SizedBox(
      //           height: 5.h,
      //           child: Marquee(
      //
      //             text: note
      //                 .replaceAll(
      //               RegExp(r'<br\s*/?>', caseSensitive: false),
      //               '   *   ',
      //             )
      //                 .replaceAll(
      //               RegExp(r'</p>\s*<p>', caseSensitive: false),
      //               '   *   ',
      //             )
      //                 .replaceAll(
      //               RegExp(r'<[^>]*>'),
      //               '',
      //             )
      //                 .replaceAll('&nbsp;', ' ')
      //                 .replaceAll('&amp;', '&')
      //                 .replaceAll('&quot;', '"')
      //                 .replaceAll('&#39;', "'")
      //                 .replaceAll(RegExp(r'\s+'), ' ')
      //                 .trim(),
      //
      //             style: TextStyle(
      //               fontFamily: fontMedium,
      //               fontSize: fontSize12,
      //               color: Colors.orange.shade900,
      //             ),
      //
      //             scrollAxis: Axis.horizontal,
      //
      //             crossAxisAlignment: CrossAxisAlignment.center,
      //
      //             blankSpace: 80,
      //
      //             velocity: 40,
      //
      //             pauseAfterRound: const Duration(seconds: 1),
      //
      //             startPadding: 10,
      //
      //             accelerationDuration:
      //             const Duration(milliseconds: 500),
      //
      //             accelerationCurve: Curves.easeIn,
      //
      //             decelerationDuration:
      //             const Duration(milliseconds: 500),
      //
      //             decelerationCurve: Curves.easeOut,
      //           ),
      //         ),
      //       ),
      //     ],
      //   ),
      // ),
    );
  }

  List<String> _extractBulletPoints(String html) {
    final text = html
        .replaceAll(
      RegExp(r'<br\s*/?>', caseSensitive: false),
      '\n',
    )
        .replaceAll(
      RegExp(r'</p>\s*<p>', caseSensitive: false),
      '\n',
    )
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .trim();

    return text
        .split(RegExp(r'[\n•]+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }
}
