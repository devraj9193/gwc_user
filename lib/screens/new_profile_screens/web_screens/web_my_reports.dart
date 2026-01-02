import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import '../../../model/dashboard_model/report_upload_model/child_report_list_model.dart';
import '../../../model/dashboard_model/report_upload_model/report_list_model.dart';
import '../../../model/error_model.dart';
import '../../../repository/api_service.dart';
import '../../../repository/consultation_repository/get_report_repository.dart';
import '../../../services/consultation_service/report_service.dart';
import '../../../utils/app_config.dart';
import '../../../widgets/constants.dart';
import '../../../widgets/pdf_view.dart';
import '../../../widgets/widgets.dart';
import 'package:http/http.dart' as http;
import '../reports_screens/get_user_reports.dart';

class WebMyReports extends StatefulWidget {
  const WebMyReports({Key? key}) : super(key: key);

  @override
  State<WebMyReports> createState() => _WebMyReportsState();
}

class _WebMyReportsState extends State<WebMyReports> {
  bool showUploadProgress = false;

  List<ChildReportListModel> userReport = [];
  List<ChildReportListModel> prescriptionReport = [];
  List<ChildReportListModel> mrReport = [];
  List<ChildReportListModel> gmgReport = [];
  List<ChildReportListModel> endReport = [];
  List<ChildReportListModel> supportDocs = [];

  List<Map<String, String>> myTabs = [];

  @override
  void initState() {
    super.initState();
    getUserReportList();
  }

  Future<void> getUserReportList() async {
    setState(() {
      showUploadProgress = true;
    });

    final res = await ReportService(repository: repository)
        .getUploadedReportListListService();

    if (res is GetReportListModel && res.data != null) {
      userReport.clear();
      prescriptionReport.clear();
      mrReport.clear();
      gmgReport.clear();
      endReport.clear();
      supportDocs.clear();

      print("🔍 Total reports received: ${res.data?.length}");

      for (var e in res.data!) {
        print("📄 Report Type: ${e.reportType}, Report URL: ${e.report}");

        switch (e.reportType) {
          case "mr_report":
            mrReport.add(e);
            break;
          case "prescription":
            prescriptionReport.add(e);
            break;
          case "gut_guide":
            gmgReport.add(e);
            break;
          case "program_end_report_user":
            endReport.add(e);
            break;
          case "support_docs":
            supportDocs.add(e);
            break;
          default:
            userReport.add(e);
        }
      }

      print("📊 Category Counts:");
      print("User Reports: ${userReport.length}");
      print("Prescription: ${prescriptionReport.length}");
      print("MR Report: ${mrReport.length}");
      print("GMG: ${gmgReport.length}");
      print("End Report: ${endReport.length}");
      print("Support Docs: ${supportDocs.length}");

      // ✅ Rebuild tabs freshly
      myTabs.clear();

      if (userReport.isNotEmpty) {
        myTabs.add({
          "text": 'User Uploaded',
          "images": "assets/images/user_reports_images.png",
        });
      }
      if (prescriptionReport.isNotEmpty) {
        myTabs.add({
          "text": 'Prescription',
          "images": "assets/images/prescription_images.png",
        });
      }
      if (mrReport.isNotEmpty) {
        myTabs.add({
          "text": 'Medical Report',
          "images": "assets/images/MR_images.jpeg",
        });
      }
      if (gmgReport.isNotEmpty) {
        myTabs.add({
          "text": 'GMG',
          "images": "assets/images/gmg_images.png",
        });
      }
      if (endReport.isNotEmpty) {
        myTabs.add({
          "text": 'End Report',
          "images": "assets/images/end_report_images.png",
        });
      }
      if (supportDocs.isNotEmpty) {
        myTabs.add({
          "text": 'Support Documents',
          "images": "assets/images/end_report_images.png",
        });
      }

      print("🧾 Final Tabs:");
      for (var tab in myTabs) {
        print("- ${tab['text']}");
      }
    } else if (res is ErrorModel) {
      AppConfig().showSnackbar(context, res.message ?? '', isError: true);
    }

    setState(() {
      showUploadProgress = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: showUploadProgress
          ? Center(
              child: buildCircularIndicator(),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 2.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 3.w),
                  child: Text(
                    "My Reports",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: kFontBold,
                      color: gBlackColor,
                      fontSize: 16.dp,
                    ),
                  ),
                ),
                SizedBox(height: 2.h),
                GridView.builder(
                    scrollDirection: Axis.vertical,
                    physics: const ScrollPhysics(),
                    shrinkWrap: true,
                    padding:
                        EdgeInsets.symmetric(horizontal: 3.w, vertical: 2.h),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      mainAxisExtent:
                          MediaQuery.of(context).size.shortestSide > 600
                              ? 30.h
                              : 25.h,
                      crossAxisSpacing: 15,
                      mainAxisSpacing: 15,
                      crossAxisCount:
                          MediaQuery.of(context).size.shortestSide > 600
                              ? 5
                              : 3,
                    ),
                    itemCount: myTabs.length,
                    itemBuilder: (context, index) {
                      return gridTile(myTabs[index]);
                    }),
              ],
            ),
    );
  }

  gridTile(dynamic items) {
    return InkWell(
      onTap: () {
        final text = items['text'];
        final pdfRoutes = {
          "Prescription": prescriptionReport,
          "Medical Report": mrReport,
          "GMG": gmgReport,
          "End Report": endReport,
        };

        if (text == "User Uploaded") {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => GetUserReports(userReport: userReport)),
          );
        }
        else if (text == "Support Documents") {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => GetUserReports(
                userReport: supportDocs,
                showUploadButton: true,
              ),
            ),
          );
        }
        else if (pdfRoutes.containsKey(text)) {
          final reportList = pdfRoutes[text] ?? [];
          if (reportList.isNotEmpty) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ReportsPdfViewScreen(
                  pdfUrl: reportList.first.report ?? '',
                  title: text,videoType: "${text}_pdf",
                ),
              ),
            );
          } else {
            AppConfig().showSnackbar(context, 'No Data', isError: true);
          }
        }
      },
      child: Container(
          decoration: BoxDecoration(
            color: gWhiteColor,
            borderRadius: BorderRadius.circular(15),
            boxShadow: const [
              BoxShadow(
                color: kLineColor,
                blurRadius: 2,
                offset: Offset(0.9, 1.5),
              ),
            ],
          ),
          child: Column(
            // crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(15),
                  topRight: Radius.circular(15),
                ),
                child: Image.asset(
                  items['images'],
                  fit: BoxFit.fill,
                  height: MediaQuery.of(context).size.shortestSide > 600
                      ? 23.h
                      : 18.h,
                  // width: double.maxFinite,
                ),
              ),
              SizedBox(height: 1.5.h),
              Padding(
                padding: EdgeInsets.only(left: 0.w),
                child: Text(
                  items['text'] ?? '',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontFamily: kFontMedium, fontSize: 14.dp),
                ),
              )
            ],
          )),
    );
  }

  final ReportRepository repository = ReportRepository(
    apiClient: ApiClient(
      httpClient: http.Client(),
    ),
  );
}
