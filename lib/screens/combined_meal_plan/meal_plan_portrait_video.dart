import 'dart:html' as html;
import 'dart:math';
import 'dart:ui_web' as ui; // for platformViewRegistry
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/dashboard_provider.dart';
import '../../widgets/constants.dart';
import '../../widgets/widgets.dart';

class MealPlanPortraitVideo extends StatefulWidget {
  final String videoUrl;
  final String heading;
  final String videoType; // 👈 pass from previous screen
  const MealPlanPortraitVideo({
    Key? key,
    required this.videoUrl,
    required this.heading,
    required this.videoType,
  }) : super(key: key);

  @override
  State<MealPlanPortraitVideo> createState() => _MealPlanPortraitVideoState();
}

class _MealPlanPortraitVideoState extends State<MealPlanPortraitVideo> {
  late html.VideoElement _videoElement;
  late String _viewType;

  @override
  void initState() {
    super.initState();

    _viewType =
    'videoElement-${DateTime.now().millisecondsSinceEpoch}-${Random().nextInt(99999)}';

    _videoElement = html.VideoElement()
      ..src = widget.videoUrl
      ..controls = true
      ..autoplay = true
      ..style.border = 'none'
      ..style.width = '100%'
      ..style.height = '100%'
      ..setAttribute('controlsList', 'nodownload nopictureinpicture')
      ..setAttribute('disablePictureInPicture', 'true');

    ui.platformViewRegistry.registerViewFactory(
      _viewType,
          (int viewId) => _videoElement,
    );
  }

  @override
  void dispose() {
    _videoElement.pause();
    _videoElement.src = '';
    _videoElement.load();
    super.dispose();
  }

  /// 🔹 Back button pressed
  Future<void> _onBackPressed(BuildContext context) async {
    // pause + cleanup
    _videoElement.pause();

    // get duration played
    final playedSeconds = _videoElement.currentTime; // in seconds ⏱
    final duration = playedSeconds.toStringAsFixed(0);

    // call provider API
    await Provider.of<DashboardProvider>(context, listen: false)
        .submitGrr(context, widget.videoType, duration);

    // Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: buildAppBar(
              () => _onBackPressed(context),
          showLogo: false,
          showChild: true,
          child: Text(
            widget.heading,
            style: TextStyle(
              fontFamily: eUser().mainHeadingFont,
              color: eUser().mainHeadingColor,
              fontSize: eUser().mainHeadingFontSize,
            ),
          ),
        ),
      ),
      body: Center(
        child: HtmlElementView(viewType: _viewType),
      ),
    );
  }
}



// class _MealPlanPortraitVideoState extends State<MealPlanPortraitVideo> {
//   late html.VideoElement _videoElement;
//   late String _viewType;
//
//   @override
//   void initState() {
//     super.initState();
//
//     // Generate unique viewType every time
//     _viewType =
//         'videoElement-${DateTime.now().millisecondsSinceEpoch}-${Random().nextInt(99999)}';
//
//     _videoElement = html.VideoElement()
//       ..src = widget.videoUrl
//       ..controls = true
//       ..autoplay = true
//       ..style.border = 'none'
//       ..style.width = '100%'
//       ..style.height = '100%'
//       ..setAttribute('controlsList', 'nodownload nopictureinpicture')
//       ..setAttribute('disablePictureInPicture', 'true');
//
//     ui.platformViewRegistry.registerViewFactory(
//       _viewType,
//       (int viewId) => _videoElement,
//     );
//   }
//
//   @override
//   void dispose() {
//     _videoElement.pause();
//     _videoElement.src = '';
//     _videoElement.load();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         automaticallyImplyLeading: false,
//         title: buildAppBar(
//           () {
//             _videoElement.pause();
//             _videoElement.src = '';
//             _videoElement.load();
//             Navigator.pop(context);
//           },
//           showLogo: false,
//           showChild: true,
//           child: Text(
//             widget.heading,
//             style: TextStyle(
//                 fontFamily: eUser().mainHeadingFont,
//                 color: eUser().mainHeadingColor,
//                 fontSize: eUser().mainHeadingFontSize),
//           ),
//         ),
//       ),
//       body: Center(
//         child: HtmlElementView(viewType: _viewType),
//       ),
//     );
//   }
// }

// class MealPlanPortraitVideo extends StatefulWidget {
//   final String videoUrl;
//   final String heading;
//   const MealPlanPortraitVideo({
//     Key? key,
//     required this.videoUrl,
//     required this.heading,
//   }) : super(key: key);
//
//   @override
//   State<MealPlanPortraitVideo> createState() => _MealPlanPortraitVideoState();
// }
//
// class _MealPlanPortraitVideoState extends State<MealPlanPortraitVideo> {
//   late html.VideoElement _videoElement;
//
//   @override
//   void initState() {
//     super.initState();
//
//     _videoElement = html.VideoElement()
//       ..src = widget.videoUrl
//       ..controls = true
//       ..autoplay = true
//       ..style.border = 'none'
//       ..style.width = '100%'
//       ..style.height = '100%'
//       ..setAttribute('controlsList', 'nodownload nopictureinpicture')
//       ..setAttribute('disablePictureInPicture', 'true');
//
//     // ignore: undefined_prefixed_name
//     ui.platformViewRegistry.registerViewFactory(
//       'videoElement-${widget.videoUrl}', // unique viewType for each video
//       (int viewId) => _videoElement,
//     );
//   }
//
//   @override
//   void dispose() {
//     _videoElement.pause();
//     _videoElement.src = '';
//     _videoElement.load();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         automaticallyImplyLeading: false,
//         title: buildAppBar(
//           () {
//             _videoElement.pause();
//             _videoElement.src = '';
//             _videoElement.load();
//             Navigator.pop(context);
//           },
//           showLogo: false,
//           showChild: true,
//           child: Text(
//             widget.heading,
//             style: TextStyle(
//                 fontFamily: eUser().mainHeadingFont,
//                 color: eUser().mainHeadingColor,
//                 fontSize: eUser().mainHeadingFontSize),
//           ),
//         ),
//       ),
//       body: Center(
//         child: HtmlElementView(viewType: 'videoElement-${widget.videoUrl}'),
//       ),
//     );
//   }
// }
