import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../../utils/responsive_helper.dart';

class ResponsiveRow extends StatelessWidget {
  final List<Widget> children;
  final double spacing;

  const ResponsiveRow({Key? key,
    required this.children,
    this.spacing = 1,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    if (responsive.isDesktop) {
      return Row(crossAxisAlignment: CrossAxisAlignment.start,
        children: children
            .expand(
              (e) => [
                Expanded(child: e),
                SizedBox(width: spacing.w),
              ],
            )
            .toList()
          ..removeLast(),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children
          .map(
            (e) => Padding(
          padding: EdgeInsets.only(bottom: spacing.h),
          child: e,
        ),
      )
          .toList(),
    );
  }
}
