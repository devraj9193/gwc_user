import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../../../widgets/constants.dart';

class EmptyWidget extends StatelessWidget {
  final String title;
  final IconData icon;
  const EmptyWidget({Key? key, required this.title, required this.icon}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      key: ValueKey(title),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: const BoxDecoration(
              color: Color(0xFFEFF3F9),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 27,
              color: const Color(0xFF667085),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: TextStyle(
              fontFamily: kFontBold,
              fontSize: 10.dp,
              color: const Color(0xFF344054),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            "No data was returned for this section.",
            style: TextStyle(
              fontFamily: fontMedium,
              fontSize: 7.5.dp,
              color: const Color(0xFF98A2B3),
            ),
          ),
        ],
      ),
    );
  }
}
