import 'dart:html' as html; // 👈 for userAgent + iframe
import 'dart:ui_web' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_customer_web/widgets/constants.dart';
import 'package:gwc_customer_web/widgets/widgets.dart';
import 'package:provider/provider.dart';

import '../providers/dashboard_provider.dart';
import '../repository/api_service.dart';
import '../repository/dashboard_repo/gut_repository/dashboard_repository.dart';
import '../services/dashboard_service/gut_service/dashboard_data_service.dart';
import 'package:http/http.dart' as http;

class ReportsPdfViewScreen extends StatefulWidget {
  final String pdfUrl;
  final String title;
  final String? isMrRead;
  final String videoType;
  final bool isWeb;
  const ReportsPdfViewScreen({
    Key? key,
    required this.pdfUrl,
    required this.title,
    this.isMrRead,
    required this.videoType,
    this.isWeb = false,
  }) : super(key: key);

  @override
  State<ReportsPdfViewScreen> createState() => _ReportsPdfViewScreenState();
}

class _ReportsPdfViewScreenState extends State<ReportsPdfViewScreen> {
  late final String _viewTypeId;
  late DateTime _startTime;
  bool _isLoading = true; // 👈 loading flag

  @override
  void initState() {
    super.initState();

    print("PDF URL : ${widget.pdfUrl}");

    _startTime = DateTime.now();

    _viewTypeId = 'pdf-viewer-${DateTime.now().millisecondsSinceEpoch}';

    final userAgent = html.window.navigator.userAgent.toLowerCase();
    final isMobile = userAgent.contains("iphone") ||
        userAgent.contains("ipad") ||
        userAgent.contains("android");

    final String viewerUrl = isMobile
        ? "https://docs.google.com/gview?embedded=true&url=${widget.pdfUrl}"
        : "${widget.pdfUrl}#toolbar=0&navpanes=0&scrollbar=0";

    // Register iframe view
    ui.platformViewRegistry.registerViewFactory(
      _viewTypeId,
      (int viewId) {
        final iframe = html.IFrameElement()
          ..src = viewerUrl
          ..style.border = 'none'
          ..style.width = '100%'
          ..style.height = '100%';

        // 👇 detect when PDF fully loaded
        iframe.onLoad.listen((event) {
          setState(() {
            _isLoading = false;
          });
        });

        return iframe;
      },
    );
  }

  late GutDataService _gutDataService;

  submitIsMrRead() async {
    _gutDataService = GutDataService(repository: repository);
    await _gutDataService.submitIsMrReadService();
  }

  Future<void> _onBackPressed(BuildContext context) async {
    final endTime = DateTime.now();
    final durationSeconds = endTime.difference(_startTime).inSeconds;

    print("⏱ PDF Viewed Duration: $durationSeconds seconds");

    await Provider.of<DashboardProvider>(context, listen: false).submitGrr(
      context,
      widget.videoType,
      durationSeconds.toString(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DashboardProvider>();

    if (widget.isMrRead == "0") {
      submitIsMrRead();
    }

    return widget.isWeb
        ? HtmlElementView(viewType: _viewTypeId)
        : PopScope(
            canPop: false,
            child: Scaffold(
              body: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding:
                          EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                      child: buildAppBar(
                        provider.isSubmitGrr
                            ? () {}
                            : () => _onBackPressed(context),
                        showLogo: false,
                        showChild: true,
                        child: Text(
                          widget.title,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: kFontBold,
                            color: gBlackColor,
                            fontSize: 16.dp,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Stack(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(10),
                            child: Container(
                              margin: EdgeInsets.symmetric(
                                  vertical: 2.h, horizontal: 3.w),
                              decoration: BoxDecoration(
                                color: gWhiteColor,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 10,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: HtmlElementView(viewType: _viewTypeId),
                            ),
                          ),
                          if (_isLoading) // 👈 show loader until iframe loaded
                            Center(
                              child: buildCircularIndicator(),
                            )
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
  }

  final GutDataRepository repository = GutDataRepository(
    apiClient: ApiClient(
      httpClient: http.Client(),
    ),
  );
}

// class ReportsPdfViewScreen extends StatefulWidget {
//   final String pdfUrl;
//   final String title;
//   final String? isMrRead;
//   final String videoType; // 👈 pass from previous screen
//   const ReportsPdfViewScreen({
//     Key? key,
//     required this.pdfUrl,
//     required this.title,
//     this.isMrRead,
//     required this.videoType,
//   }) : super(key: key);
//
//   @override
//   State<ReportsPdfViewScreen> createState() => _ReportsPdfViewScreenState();
// }
//
// class _ReportsPdfViewScreenState extends State<ReportsPdfViewScreen> {
//   static const String _viewTypeId = 'pdf-viewer-element';
//
//   late DateTime _startTime;
//
//   @override
//   void initState() {
//     super.initState();
//
//     print("PDF URL : ${widget.pdfUrl}");
//
//     // Start timer when entering screen
//     _startTime = DateTime.now();
//
//     // Direct PDF embed — no Google Docs Viewer toolbar
//     final String viewerUrl =
//         "${widget.pdfUrl}#toolbar=0&navpanes=0&scrollbar=0";
//
//     // Register the view
//     ui.platformViewRegistry.registerViewFactory(
//       _viewTypeId,
//       (int viewId) {
//         final iframe = IFrameElement()
//           ..src = viewerUrl
//           ..style.border = 'none'
//           ..style.width = '100%'
//           ..style.height = '100%';
//         return iframe;
//       },
//     );
//   }
//
//   late GutDataService _gutDataService;
//
//   submitIsMrRead() async {
//     _gutDataService = GutDataService(repository: repository);
//     await _gutDataService.submitIsMrReadService();
//   }
//
//   /// 🔹 Back button pressed
//   Future<void> _onBackPressed(BuildContext context) async {
//
//     final endTime = DateTime.now();
//     final durationSeconds = endTime.difference(_startTime).inSeconds;
//
//     print("⏱ PDF Viewed Duration: $durationSeconds seconds");
//
//     // call provider API
//     await Provider.of<DashboardProvider>(context, listen: false)
//         .submitGrr(context, widget.videoType, durationSeconds.toString(),);
//
//     // Navigator.pop(context);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     if (widget.isMrRead == "0") {
//       submitIsMrRead();
//     }
//
//     return PopScope(
//       canPop: false,
//       child: Scaffold(
//         body: SafeArea(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Padding(
//                 padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
//                 child: buildAppBar(
//                       () => _onBackPressed(context),
//                   showLogo: false,
//                   showChild: true,
//                   child: Text(
//                     widget.title,
//                     textAlign: TextAlign.center,
//                     style: TextStyle(
//                       fontFamily: kFontBold,
//                       color: gBlackColor,
//                       fontSize: 16.dp,
//                     ),
//                   ),
//                 ),
//               ),
//               Expanded(
//                 child: Padding(
//                   padding: const EdgeInsets.all(10),
//                   child: Container(
//                     margin:
//                         EdgeInsets.symmetric(vertical: 2.h, horizontal: 3.w),
//                     decoration: BoxDecoration(
//                       color: gWhiteColor,
//                       borderRadius: BorderRadius.circular(20),
//                       boxShadow: const [
//                         BoxShadow(
//                           color: Colors.black12,
//                           blurRadius: 10,
//                           spreadRadius: 2,
//                         ),
//                       ],
//                     ),
//                     child: HtmlElementView(viewType: _viewTypeId),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   final GutDataRepository repository = GutDataRepository(
//     apiClient: ApiClient(
//       httpClient: http.Client(),
//     ),
//   );
// }

// class ReportsPdfViewScreen extends StatefulWidget {
//   final String? pdfUrl;
//   final String? title;
//   const ReportsPdfViewScreen({
//     Key? key,
//     this.pdfUrl,
//     this.title,
//   }) : super(key: key);
//
//   @override
//   State<ReportsPdfViewScreen> createState() => _ReportsPdfViewScreenState();
// }
//
// class _ReportsPdfViewScreenState extends State<ReportsPdfViewScreen> {
//
//   @override
//   Widget build(BuildContext context) {
//     debugPrint("PDF Url : ${widget.pdfUrl}");
//
//     final String viewerUrl = widget.pdfUrl ?? '';
//
//     // ignore: undefined_prefixed_name
//     ui.platformViewRegistry.registerViewFactory(
//       viewerUrl,
//           (int viewId) => IFrameElement()
//         ..src = viewerUrl
//         ..style.border = 'none'
//         ..style.width = '100%'
//         ..style.height = '100%',
//     );
//
//     return PopScope(
//       canPop: false,
//       child: Scaffold(
//         body: SafeArea(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Padding(
//                 padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
//                 child: buildAppBar(
//                   () {
//                     Navigator.pop(context);
//                   },
//                   showLogo: false,
//                   showChild: true,
//                   child: Text(
//                     widget.title ?? '',
//                     textAlign: TextAlign.center,
//                     style: TextStyle(
//                       fontFamily: kFontBold,
//                       color: gBlackColor,
//                       fontSize: 16.dp,
//                     ),
//                   ),
//                 ),
//               ),
//               SizedBox(height: 2.h),
//               Expanded(
//                 child: HtmlElementView(
//                   viewType: 'pdf-viewer-$viewerUrl',
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
