import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_customer_web/widgets/common_divider.dart';
import 'package:intl/intl.dart';

import '../../../model/dashboard_model/report_upload_model/child_report_list_model.dart';
import '../../../model/error_model.dart';
import '../../../repository/api_service.dart';
import '../../../repository/consultation_repository/get_report_repository.dart';
import '../../../services/consultation_service/report_service.dart';
import '../../../utils/app_config.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/app_bar_widgets/common_app_bar_widget.dart';
import '../../../widgets/button_widget.dart';
import '../../../widgets/constants.dart';
import '../../../widgets/iamge_picker_widget/thumbnail_view.dart';
import '../../../widgets/pdf_view.dart';
import '../../../widgets/show_photo_viewer.dart';
import 'package:http/http.dart' as http;

import 'my_reports_screen.dart';

class GetUserReports extends StatefulWidget {
  final List<ChildReportListModel> userReport;
  final bool showUploadButton;
  final bool isWeb;
  const GetUserReports(
      {Key? key,
      required this.userReport,
      this.showUploadButton = false,
      this.isWeb = false})
      : super(key: key);

  @override
  State<GetUserReports> createState() => _GetUserReportsState();
}

class _GetUserReportsState extends State<GetUserReports> {
  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return widget.isWeb
        ? mainView(responsive)
        : Scaffold(
            backgroundColor: gBgColor,
            appBar: CommonAppBarWidget(
              showLogo: true,
              customAction: (widget.showUploadButton)
                  ? GestureDetector(
                      onTap: () {
                        chooseFileUsingFilePicker();
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            vertical: 1.h, horizontal: 2.w),
                        margin: EdgeInsets.only(right: 2.w),
                        decoration: BoxDecoration(
                          color: gSitBackBgColor,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.upload_file,
                              color: gBlackColor,
                              size: 2.5.h,
                            ),
                            // SizedBox(width: 1.w),
                            Text(
                              "Upload",
                              style: TextStyle(
                                  color: gBlackColor,
                                  fontFamily: kFontMedium,
                                  fontSize: 8.dp),
                            ),
                          ],
                        ),
                      ),
                    )
                  : SizedBox(),
              onBackTap: () => Navigator.pop(context),
            ),
            body: mainView(responsive),
          );

    // return SafeArea(
    //   child: Scaffold(
    //     appBar: AppBar(
    //       automaticallyImplyLeading: false,
    //       title: buildAppBar(
    //         () {
    //           Navigator.pop(context);
    //         },
    //       ),
    //       actions: widget.showUploadButton ? [] :[
    //         GestureDetector(
    //           onTap: () {
    //             chooseFileUsingFilePicker();
    //           },
    //           child: Container(
    //             padding: EdgeInsets.symmetric(vertical: 1.h, horizontal: 2.w),
    //             decoration: BoxDecoration(
    //               color: gSitBackBgColor,
    //               borderRadius: BorderRadius.circular(10),
    //             ),
    //             child: Row(
    //               children: [
    //                 Icon(
    //                   Icons.upload_file,
    //                   color: gBlackColor,
    //                   size: 2.5.h,
    //                 ),
    //                 // SizedBox(width: 1.w),
    //                 Text(
    //                   "Upload",
    //                   style: TextStyle(
    //                       color: gBlackColor,
    //                       fontFamily: kFontMedium,
    //                       fontSize: 8.dp),
    //                 ),
    //               ],
    //             ),
    //           ),
    //         ),
    //         SizedBox(width: 3.w),
    //       ],
    //     ),
    //     body: Padding(
    //       padding: EdgeInsets.symmetric(horizontal: 3.w),
    //       child: SizedBox(
    //         width: MediaQuery.of(context).size.shortestSide > 600
    //             ? 40.w
    //             : double.maxFinite,
    //         child: mainView(responsive),
    //       ),
    //     ),
    //   ),
    // );
  }

  int? hoveredCardId;
  int? hoveredImageId;

  mainView(ResponsiveHelper responsive) {
    List<Map<String, dynamic>> allReports = [];

    for (var ind in widget.userReport) {
      List<String> reportNameList =
          ind.report.toString().split("/").last.split(',');

      var origin = Uri.parse(ind.report.toString()).origin;

      var path = Uri.parse(ind.report.toString()).path;

      var dir = path.substring(0, path.lastIndexOf('/')) + "/";

      for (var file in reportNameList) {
        allReports.add({
          "model": ind,
          "url": origin + dir + file,
          "fileName": file,
        });
      }
    }

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: 2.w,
        vertical: 2.h,
      ),
      child: Center(
        child: Wrap(
          spacing: responsive.isDesktop ? 1.w : 3.w,
          runSpacing: 2.h,
          children: List.generate(allReports.length, (i) {
            final item = allReports[i];

            final ChildReportListModel ind = item["model"];

            final String url = item["url"];

            final String fileName = item["fileName"];

            bool isImage = url.toLowerCase().contains(".jpg") ||
                url.toLowerCase().contains(".png") ||
                url.toLowerCase().contains(".jpeg");

            final bool isCardHovered = hoveredCardId == i;
            final bool isImageHovered = hoveredImageId == i;

            return MouseRegion(
              onEnter: (_) {
                setState(() {
                  hoveredCardId = i;
                });
              },
              onExit: (_) {
                setState(() {
                  hoveredCardId = null;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                transform: isCardHovered
                    ? (Matrix4.identity()..scale(1.01))
                    : Matrix4.identity(),
                width: responsive.isMobile
                    ? 43.w
                    : responsive.isTablet
                        ? 28.w
                        : 200,

                /// 🔥 CARD STYLE
                decoration: BoxDecoration(
                  color: isCardHovered ? Colors.white : gWhiteColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: borderColor,
                    width: isCardHovered ? 1.2 : 1,
                  ),
                  boxShadow: isCardHovered
                      ? [
                          BoxShadow(
                            color: gBlackColor
                                .withAlpha(AlphaHelper.fromOpacity(0.12)),
                            blurRadius: 15,
                            offset: const Offset(0, 6),
                          ),
                        ]
                      : [
                          BoxShadow(
                            color: gBlackColor
                                .withAlpha(AlphaHelper.fromOpacity(0.05)),
                            blurRadius: 2,
                            offset: const Offset(0, 2),
                          ),
                        ],
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () {
                    if (isImage) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (ctx) => CustomPhotoViewer(url: url),
                        ),
                      );
                    } else {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ReportsPdfViewScreen(
                            pdfUrl: url,
                            title: "My Reports",
                            videoType: "my_reports_pdf",
                          ),
                        ),
                      );
                    }
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      /// PREVIEW
                      MouseRegion(
                        onEnter: (_) {
                          setState(() {
                            hoveredImageId = i;
                          });
                        },
                        onExit: (_) {
                          setState(() {
                            hoveredImageId = null;
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          transform: isImageHovered
                              ? (Matrix4.identity()..translate(0, -3))
                              : Matrix4.identity(),
                          curve: Curves.easeInOut,
                          margin: const EdgeInsets.all(10),
                          height: responsive.isDesktop
                              ? 22.h
                              : responsive.isTablet
                                  ? 20.h
                                  : 18.h,
                          width: double.infinity,
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: borderColor,
                              width: isImageHovered ? 1.5 : 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black
                                    .withOpacity(isImageHovered ? 0.12 : 0.05),
                                blurRadius: isImageHovered ? 18 : 6,
                                offset: Offset(
                                  0,
                                  isImageHovered ? 8 : 2,
                                ),
                              ),
                            ],
                          ),
                          child: isImage
                              ? ThumbnailView(
                                  context: context,
                                  imageUrl: url,
                                  fileName: fileName,
                                  height: double.maxFinite,
                                  width: double.maxFinite,
                                  fit: BoxFit.contain,
                                  enablePreview: false,
                                )
                              : ReportsPdfViewScreen(
                                  pdfUrl: url,
                                  title: fileName,
                                  videoType: "my_reports_pdf",
                                  isWeb: true,
                                ),
                        ),
                      ),

                      /// DETAILS
                      Column(
                        children: [
                          const CommonDivider(verticalMargin: 0, opacity: 0.4),
                          Container(
                            decoration: BoxDecoration(
                              color: isImage
                                  ? Colors.blue.shade50
                                  : Colors.red.shade50,
                              borderRadius: const BorderRadius.only(
                                  bottomLeft: Radius.circular(12),
                                  bottomRight: Radius.circular(12)),
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: responsive.isDesktop ? 1.w : 3.w,
                              vertical: 1.5.h,
                            ),
                            child: Row(
                              children: [
                                /// FILE ICON
                                Container(
                                  padding: EdgeInsets.all(0.8.h),
                                  decoration: BoxDecoration(
                                    color: isImage ? Colors.blue : Colors.red,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    isImage
                                        ? Icons.image_outlined
                                        : Icons.picture_as_pdf_outlined,
                                    color: gWhiteColor,
                                    size: 2.5.h,
                                  ),
                                ),
                                SizedBox(width: 1.w),

                                /// DETAILS
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        fileName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: fontSize12,
                                          color: gBlackColor,
                                          fontFamily: fontMedium,
                                        ),
                                      ),
                                      SizedBox(height: 0.3.h),
                                      Text(
                                        DateFormat('dd MMM yyyy')
                                            .format(ind.createdAt!),
                                        style: TextStyle(
                                          fontSize: fontSize10,
                                          color: gGreyColor,
                                          fontFamily: fontMedium,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  // mainView(ResponsiveHelper responsive) {
  //   return SingleChildScrollView(
  //     padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 2.h),
  //     child: Wrap(
  //       spacing: 1.w,
  //       runSpacing: 2.h,
  //       children: List.generate(
  //         widget.userReport.length,
  //             (index) {
  //           ChildReportListModel ind = widget.userReport[index];
  //
  //           List<String> reportNameList =
  //           ind.report.toString().split("/").last.split(',');
  //
  //           return Wrap(
  //             spacing: 1.w,
  //             runSpacing: 2.h,
  //             children: List.generate(
  //               reportNameList.length,
  //                   (i) {
  //                 final bool isHovered =
  //                     hoveredIndex == (index * 1000 + i);
  //
  //                 return MouseRegion(
  //                   onEnter: (_) {
  //                     setState(() {
  //                       hoveredIndex = (index * 1000 + i);
  //                     });
  //                   },
  //                   onExit: (_) {
  //                     setState(() {
  //                       hoveredIndex = -1;
  //                     });
  //                   },
  //                   child: AnimatedContainer(
  //                     duration: const Duration(milliseconds: 250),
  //                     curve: Curves.easeInOut,
  //                     transform: Matrix4.identity()
  //                       ..translate(0.0, isHovered ? -6.0 : 0.0)
  //                       ..scale(isHovered ? 1.01 : 1.0),
  //
  //                     width: responsive.isDesktop
  //                         ? 29.w
  //                         : responsive.isTablet
  //                         ? 45.w
  //                         : 96.w,
  //
  //                     child: GestureDetector(
  //                       onTap: () async {
  //                         var origin =
  //                             Uri.parse(ind.report.toString()).origin;
  //
  //                         var path =
  //                             Uri.parse(ind.report.toString()).path;
  //
  //                         var dir = path.substring(
  //                             0, path.lastIndexOf('/')) +
  //                             "/";
  //
  //                         final url =
  //                             origin + dir + reportNameList[i];
  //
  //                         if (url.isNotEmpty) {
  //                           if (url.toLowerCase().contains(".jpg") ||
  //                               url.toLowerCase().contains(".png") ||
  //                               url.toLowerCase().contains(".jpeg")) {
  //                             Navigator.push(
  //                               context,
  //                               MaterialPageRoute(
  //                                 builder: (ctx) =>
  //                                     CustomPhotoViewer(url: url),
  //                               ),
  //                             );
  //                           } else {
  //                             Navigator.push(
  //                               context,
  //                               MaterialPageRoute(
  //                                 builder: (_) =>
  //                                     ReportsPdfViewScreen(
  //                                       pdfUrl: url,
  //                                       title: "My Reports",
  //                                       videoType: "my_reports_pdf",
  //                                     ),
  //                               ),
  //                             );
  //                           }
  //                         }
  //                       },
  //                       child: AnimatedContainer(
  //                         duration:
  //                         const Duration(milliseconds: 250),
  //                         padding: EdgeInsets.symmetric(
  //                           vertical: 2.h,
  //                           horizontal: responsive.isDesktop ? 1.w : 3.w,
  //                         ),
  //                         decoration: BoxDecoration(
  //                           color: gWhiteColor,
  //                           borderRadius:
  //                           BorderRadius.circular(16),
  //
  //                           border: Border.all(
  //                             color: isHovered
  //                                 ? gPrimaryColor
  //                                 .withOpacity(0.4)
  //                                 : Colors.grey
  //                                 .withOpacity(0.15),
  //                           ),
  //
  //                           boxShadow: [
  //                             BoxShadow(
  //                               color: isHovered
  //                                   ? Colors.black
  //                                   .withOpacity(0.15)
  //                                   : Colors.grey
  //                                   .withOpacity(0.10),
  //                               blurRadius:
  //                               isHovered ? 16 : 8,
  //                               offset: Offset(
  //                                   0, isHovered ? 6 : 3),
  //                             ),
  //                           ],
  //                         ),
  //                         child: Row(
  //                           children: [
  //                             Container(
  //                               padding: EdgeInsets.all(1.h),
  //                               decoration: BoxDecoration(
  //                                 color: gsecondaryColor
  //                                     .withOpacity(0.08),
  //                                 borderRadius:
  //                                 BorderRadius.circular(12),
  //                               ),
  //                               child: Image.asset(
  //                                 "assets/images/Group 2722.png",
  //                                 height: responsive.isMobile
  //                                     ? 3.5.h
  //                                     : 4.h,
  //                               ),
  //                             ),
  //
  //                             SizedBox(width:  responsive.isDesktop ? 1.w : 3.w),
  //
  //                             Expanded(
  //                               child: Text(
  //                                 reportNameList[i],
  //                                 overflow:
  //                                 TextOverflow.ellipsis,
  //                                 maxLines: 2,
  //                                 style: TextStyle(
  //                                   height: 1.3,
  //                                   fontFamily: kFontMedium,
  //                                   color: gBlackColor,
  //                                   fontSize:
  //                                   responsive.isDesktop
  //                                       ? 10.dp
  //                                       : 9.dp,
  //                                 ),
  //                               ),
  //                             ),
  //
  //                             SizedBox(width: 2.w),
  //
  //                             AnimatedContainer(
  //                               duration: const Duration(
  //                                   milliseconds: 250),
  //                               transform:
  //                               Matrix4.translationValues(
  //                                 isHovered ? 4 : 0,
  //                                 0,
  //                                 0,
  //                               ),
  //                               child: Icon(
  //                                 Icons
  //                                     .arrow_forward_ios_rounded,
  //                                 color: gsecondaryColor,
  //                                 size: responsive.isMobile
  //                                     ? 1.8.h
  //                                     : 2.h,
  //                               ),
  //                             ),
  //                           ],
  //                         ),
  //                       ),
  //                     ),
  //                   ),
  //                 );
  //               },
  //             ),
  //           );
  //         },
  //       ),
  //     ),
  //   );
  // }

  List<PlatformFile> medicalRecords = [];

  void chooseFileUsingFilePicker() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowMultiple: true,
      onFileLoading: (FilePickerStatus status) => print(status),
      allowedExtensions: ['png', 'jpg', 'jpeg', 'pdf'],
    );

    if (result == null) return;

    medicalRecords = result.files;

    showUploadFilesList();

    print("medical Records : $medicalRecords");

    setState(() {});
  }

  bool showSubmitProgress = false;

  var submitProgressState;

  showUploadFilesList() {
    return showDialog(
        context: context,
        builder: (_) {
          return StatefulBuilder(builder: (_, setState) {
            submitProgressState = setState;
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.0),
              ),
              child: Container(
                height: 40.h,
                padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 5.w),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // SizedBox(width: 26.w),
                        Expanded(
                          child: Center(
                            child: Text(
                              'Upload Files',
                              style: TextStyle(
                                  fontFamily: "GothamRoundedBold_21016",
                                  color: gTextColor,
                                  fontSize: 12.sp),
                            ),
                          ),
                        ),
                        // SizedBox(width: 26.w),
                        InkWell(
                          onTap: () {
                            Navigator.pop(context);
                          },
                          child: Icon(
                            Icons.clear,
                            color: gBlackColor,
                            size: 2.5.h,
                          ),
                        ),
                        SizedBox(
                          width: 5,
                        )
                      ],
                    ),
                    SizedBox(height: 1.h),
                    if (medicalRecords.isNotEmpty)
                      Expanded(
                        child: SingleChildScrollView(
                          child: ListView.builder(
                            itemCount: medicalRecords.length,
                            shrinkWrap: true,
                            scrollDirection: Axis.vertical,
                            physics: const ScrollPhysics(),
                            itemBuilder: (context, index) {
                              final file = medicalRecords[index];
                              return buildPopUpRecordList(file, setState,
                                  index: index);
                            },
                          ),
                        ),
                      ),
                    Padding(
                      padding:
                          EdgeInsets.symmetric(vertical: 1.h, horizontal: 5.w),
                      child: Center(
                        child: ButtonWidget(
                          onPressed: () async {
                            submitUserRequestedUploadReport();
                          },
                          text: 'Submit',
                          isLoading: showSubmitProgress,
                          // buttonWidth: 20.w,
                        ),
                        // IntrinsicWidth(
                        //   child: GestureDetector(
                        //     onTap: () async {
                        //       submitUserRequestedUploadReport();
                        //     },
                        //     child: Container(
                        //       margin: EdgeInsets.only(top: 3.h),
                        //       padding: EdgeInsets.symmetric(
                        //           vertical: 1.5.h, horizontal: 10.w),
                        //       decoration: BoxDecoration(
                        //         color: eUser().buttonColor,
                        //         borderRadius: BorderRadius.circular(8),
                        //         // border:
                        //         //     Border.all(color: gMainColor, width: 1),
                        //       ),
                        //       child: (showSubmitProgress)
                        //           ? buildThreeBounceIndicator(
                        //               color: gWhiteColor)
                        //           : Center(
                        //               child: Text(
                        //                 'Submit',
                        //                 style: TextStyle(
                        //                   fontFamily: kFontBold,
                        //                   color: gWhiteColor,
                        //                   fontSize: 11.dp,
                        //                 ),
                        //               ),
                        //             ),
                        //     ),
                        //   ),
                        // ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          });
        });
  }

  buildPopUpRecordList(PlatformFile filename, Function setstate, {int? index}) {
    return ListTile(
      shape: const Border(bottom: BorderSide()),
      // leading: SizedBox(
      //     width: 50, height: 50, child: Image.file(File(filename.path!))),
      title: Text(
        filename.name,
        textAlign: TextAlign.start,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontFamily: kFontBold,
          fontSize: 11.dp,
        ),
      ),
      trailing: GestureDetector(
        onTap: () {
          medicalRecords.removeAt(index!);
          // item.removeAt(index);
          // _finalFiles.removeAt(index);
          setstate(() {});
        },
        child: const Icon(
          Icons.delete_outline_outlined,
          color: gMainColor,
        ),
      ),
    );
  }

  submitUserRequestedUploadReport() async {
    submitProgressState(() {
      showSubmitProgress = true;
    });

    widget.userReport.clear();

    final res = await ReportService(repository: repository)
        .submitUserReportUploadService(medicalRecords);
    print("submitDoctorRequestedReport res: $res");
    if (res.runtimeType == ErrorModel) {
      submitProgressState(() {
        showSubmitProgress = false;
      });
      final result = res as ErrorModel;
      AppConfig().showSnackbar(context, result.message ?? '', isError: true);
    } else {
      submitProgressState(() {
        showSubmitProgress = false;
      });
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (ctx) => const MyReportsScreen(),
        ),
      );
      setState(() {});
    }
    submitProgressState(() {
      showSubmitProgress = false;
    });
  }

  final ReportRepository repository = ReportRepository(
    apiClient: ApiClient(
      httpClient: http.Client(),
    ),
  );
}
